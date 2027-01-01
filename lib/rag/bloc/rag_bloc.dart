import 'dart:async';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter/services.dart' show rootBundle;
import 'package:gita/data/models/chapter.dart';
import 'package:gita/rag/models/retrieved_shloka.dart';
import 'package:gita/rag/services/bm25_retriever.dart';
import 'package:gita/rag/services/edge_ai_llm_engine.dart';
import 'package:gita/rag/services/edge_ai_model_manager.dart';
import 'package:gita/rag/services/embedding_engine.dart';
import 'package:gita/rag/services/hybrid_retriever.dart';
import 'package:gita/rag/services/llm_engine.dart';
import 'package:gita/rag/services/rag_config.dart';
import 'package:gita/rag/services/rag_guardrails.dart';
import 'package:gita/rag/services/rag_prompt_builder.dart';
import 'package:gita/rag/services/rag_query_analyzer.dart';
import 'package:gita/rag/services/rag_session_store.dart';
import 'package:gita/rag/services/semantic_cache.dart';
import 'package:gita/rag/services/vector_retriever.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

part 'rag_event.dart';
part 'rag_state.dart';

class RagBloc extends HydratedBloc<RagEvent, RagState> {
  RagBloc({
    Bm25Retriever? retriever,
    VectorRetriever? vectorRetriever,
    EmbeddingEngine? embeddingEngine,
    EdgeAiModelManager? modelManager,
    LlmEngine? engine,
  })  : _retriever = retriever ?? Bm25Retriever(),
        _vector = vectorRetriever ?? VectorRetriever(),
        _embeddingEngine = embeddingEngine ?? EdgeAiEmbeddingEngine(),
        _modelManager = modelManager ?? const EdgeAiModelManager(),
        _engine = engine ?? const RetrievalOnlyEngine(),
        super(
          RagState(engineName: (engine ?? const RetrievalOnlyEngine()).name),
        ) {
    _hybrid = HybridRetriever(bm25: _retriever, vector: _vector);
    on<IndexGita>(_onIndexGita);
    on<AskGita>(_onAskGita);
    on<ClearRagChat>(_onClearChat);
    on<NewRagSession>(_onNewSession);
    on<SelectRagSession>(_onSelectSession);
    on<DeleteRagSession>(_onDeleteSession);
    on<SetLlmEngine>(_onSetLlmEngine);
    on<DownloadLocalModel>(_onDownloadLocalModel);
    on<CancelRagGeneration>(_onCancelGeneration);
    on<SetAnswerStyle>(_onSetAnswerStyle);
    on<ReleaseModelMemory>(_onReleaseModelMemory);
    on<SetVoiceSettings>(_onSetVoiceSettings);
    on<RestoreBestLocalLlm>(_onRestoreBestLocalLlm);
    Future.microtask(() {
      if (!isClosed) add(const RestoreBestLocalLlm());
    });
  }

  Bm25Retriever _retriever;
  final VectorRetriever _vector;
  late HybridRetriever _hybrid;
  final EmbeddingEngine _embeddingEngine;
  final EdgeAiModelManager _modelManager;
  LlmEngine _engine;
  bool _cancelRequested = false;

  Future<void> _onIndexGita(IndexGita event, Emitter<RagState> emit) async {
    if (event.chapters.isEmpty || state.isIndexing) return;
    emit(state.copyWith(isIndexing: true));
    try {
      await RagConfig.loadFromAssets();
      final built = await foundation.compute(_buildBm25Index, event.chapters);
      _retriever = built;
      await _tryLoadVectorAsset();
      _hybrid = HybridRetriever(bm25: _retriever, vector: _vector);
      final bestPreset = await _restoreLocalLlmIfInstalled();
      final hydratedSessions = state.sessions
          .map(
            (s) => s.copyWith(
              messages: s.messages
                  .map(
                    (m) => m.citations.isEmpty && m.citationRefs.isNotEmpty
                        ? m.copyWith(
                            citations: RagSessionStore.resolveCitations(m.citationRefs, _retriever),
                          )
                        : m,
                  )
                  .toList(),
            ),
          )
          .toList();
      final active = state.activeSessionId == null
          ? null
          : hydratedSessions.cast<RagSession?>().firstWhere(
                (s) => s?.id == state.activeSessionId,
                orElse: () => null,
              );
      emit(
        state.copyWith(
          isIndexed: _retriever.isIndexed,
          isIndexing: false,
          hasVectorIndex: _vector.isLoaded,
          engineName: _engine.name,
          useLocalLlm: bestPreset != null ? true : state.useLocalLlm,
          selectedModelId: bestPreset?.id ?? state.selectedModelId,
          sessions: hydratedSessions,
          messages: active?.messages ?? state.messages,
        ),
      );
    } on Exception catch (e) {
      emit(state.copyWith(isIndexing: false, error: e.toString()));
    }
  }

  Future<void> _onRestoreBestLocalLlm(
    RestoreBestLocalLlm event,
    Emitter<RagState> emit,
  ) async {
    final best = await _restoreLocalLlmIfInstalled();
    if (best == null) return;
    emit(
      state.copyWith(
        useLocalLlm: true,
        selectedModelId: best.id,
        engineName: _engine.name,
      ),
    );
  }

  Future<EdgeAiModelPreset?> _restoreLocalLlmIfInstalled() async {
    try {
      final best = await _modelManager.bestInstalledModel();
      if (best != null) {
        final llm = EdgeAiLlmEngine(modelLabel: best.displayName);
        _engine = llm;
        unawaited(llm.warmUp().catchError((_) {}));
        return best;
      }
    } catch (_) {
      // Keep RetrievalOnlyEngine if EdgeAI runtime isn't ready.
    }
    return null;
  }

  Future<void> _tryLoadVectorAsset() async {
    if (_vector.isLoaded) return;
    for (final path in const ['gita/embeddings_v2.bin', 'gita/embeddings.bin']) {
      try {
        final data = await rootBundle.load(path);
        _vector.loadFromBytes(Uint8List.sublistView(data));
        return;
      } catch (_) {
        // Try next available embeddings binary format.
      }
    }
  }

  Future<void> _onAskGita(AskGita event, Emitter<RagState> emit) async {
    final question = event.question.trim();
    if (question.isEmpty || state.isGenerating) return;

    final userMessage = RagMessage(isUser: true, text: question);
    final updatedMessages = <RagMessage>[...state.messages, userMessage];

    final effectiveLang = RagQueryAnalyzer.detectQuestionLanguage(
      question,
      fallback: event.languageCode,
    );

    // Input guardrails: crisis helpline, prompt-injection defense, length cap.
    final block = RagGuardrails.checkInput(
      question,
      languageCode: effectiveLang,
    );
    if (block != null) {
      final finalMessages = <RagMessage>[
        ...updatedMessages,
        RagMessage(
          isUser: false,
          text: block.message,
          retrievalMs: 0,
          generationMs: 0,
        ),
      ];
      final saved = RagSessionStore.upsertSession(
        sessions: state.sessions,
        activeId: state.activeSessionId,
        messages: finalMessages,
      );
      emit(
        state.copyWith(
          messages: finalMessages,
          sessions: saved.$1,
          activeSessionId: saved.$2,
          error: null,
        ),
      );
      return;
    }

    final history = RagSessionStore.extractRecentHistory(state.messages, limit: 3);
    final isRetrievalMode = _engine.name == 'Retrieval Mode';
    final isFollowUp = !isRetrievalMode &&
        history.isNotEmpty &&
        RagQueryAnalyzer.looksLikeFollowUp(question);
    final prevQ = isFollowUp ? history.last.question : '';
    final scope = SemanticCache.scopePrefix(
      engineName: _engine.name,
      languageCode: effectiveLang,
      styleName: state.answerStyle.name,
      previousQuestion: prevQ,
    );
    final cacheKey = '$scope${question.toLowerCase()}';

    // Check exact + token-based semantic cache immediately (zero compute).
    final earlyHit = SemanticCache.lookup(
      cache: state.answerCache,
      scopePrefix: scope,
      question: question,
    );
    if (earlyHit != null) {
      final cached = earlyHit.entry;
      final citations = RagSessionStore.resolveCitations(cached.refs, _retriever);
      final finalMessages = <RagMessage>[
        ...updatedMessages,
        RagMessage(
          isUser: false,
          text: cached.answer,
          citations: citations,
          citationRefs: cached.refs,
          retrievalMs: cached.retrievalMs ?? 0,
          generationMs: 0,
        ),
      ];
      final saved = RagSessionStore.upsertSession(
        sessions: state.sessions,
        activeId: state.activeSessionId,
        messages: finalMessages,
      );
      emit(
        state.copyWith(
          messages: finalMessages,
          sessions: saved.$1,
          activeSessionId: saved.$2,
          error: null,
        ),
      );
      return;
    }

    _cancelRequested = false;
    final assistantIndex = updatedMessages.length;
    final streamingMessages = <RagMessage>[
      ...updatedMessages,
      const RagMessage(isUser: false, text: ''),
    ];

    emit(
      state.copyWith(
        isGenerating: true,
        streamingText: '',
        messages: List<RagMessage>.of(streamingMessages),
        error: null,
      ),
    );

    try {
      final retrievalWatch = Stopwatch()..start();
      // Only rewrite with previous question on genuine follow-ups (and never
      // in Retrieval Mode, where mixing old queries repeats stale verses and
      // lets off-topic questions bypass the abstention guardrail).
      final retrievalQuery =
          isFollowUp ? '${history.last.question} $question' : question;
      Float32List? queryEmbedding;
      if (_vector.isLoaded &&
          _vector.isCompatibleEmbeddingModel &&
          _embeddingEngine.isReady) {
        try {
          final rawVec = await _embeddingEngine.embedQuery(
            retrievalQuery,
            targetDimensions: _vector.dimensions,
          );
          if (rawVec != null && rawVec.length == _vector.dimensions) {
            queryEmbedding = rawVec;
          }
        } catch (_) {
          // Fall back cleanly to BM25 if the installed embedder fails to load.
        }
      }

      // Check vector semantic cache once queryEmbedding is available.
      if (queryEmbedding != null) {
        final vectorHit = SemanticCache.lookup(
          cache: state.answerCache,
          scopePrefix: scope,
          question: question,
          queryEmbedding: queryEmbedding,
        );
        if (vectorHit != null) {
          final cached = vectorHit.entry;
          final citations = RagSessionStore.resolveCitations(cached.refs, _retriever);
          streamingMessages[assistantIndex] = RagMessage(
            isUser: false,
            text: cached.answer,
            citations: citations,
            citationRefs: cached.refs,
            retrievalMs: retrievalWatch.elapsedMilliseconds,
            generationMs: 0,
          );
          final saved = RagSessionStore.upsertSession(
            sessions: state.sessions,
            activeId: state.activeSessionId,
            messages: streamingMessages,
          );
          emit(
            state.copyWith(
              isGenerating: false,
              streamingText: '',
              messages: List<RagMessage>.of(streamingMessages),
              sessions: saved.$1,
              activeSessionId: saved.$2,
            ),
          );
          return;
        }
      }
      final topK = _engine.name == 'Retrieval Mode'
          ? 4
          : (state.answerStyle == RagAnswerStyle.detailed ? 4 : 3);
      final retrieved = _hybrid.search(
        retrievalQuery,
        queryEmbedding: queryEmbedding,
        topK: topK,
      );
      retrievalWatch.stop();
      final retrievalMs = retrievalWatch.elapsedMilliseconds;

      // Low-confidence abstention guardrail (avoid feeding weak matches to LLM).
      final usingRrf = queryEmbedding != null && _vector.isLoaded;
      final queryTokenCount = Bm25Retriever.tokenize(retrievalQuery).toSet().length;
      final hasGlossaryFacts =
          RagPromptBuilder.matchGlossaryFacts(question).isNotEmpty;
      if (!RagGuardrails.hasSufficientContext(
        retrieved,
        isRrfScore: usingRrf,
        queryTokenCount: queryTokenCount,
        hasGlossaryFacts: hasGlossaryFacts,
      )) {
        final abstainText = RagGuardrails.abstentionMessage(
          languageCode: effectiveLang,
        );
        streamingMessages[assistantIndex] = RagMessage(
          isUser: false,
          text: abstainText,
          retrievalMs: retrievalMs,
          generationMs: 0,
        );
        final saved = RagSessionStore.upsertSession(
          sessions: state.sessions,
          activeId: state.activeSessionId,
          messages: streamingMessages,
        );
        emit(
          state.copyWith(
            isGenerating: false,
            streamingText: '',
            messages: List<RagMessage>.of(streamingMessages),
            sessions: saved.$1,
            activeSessionId: saved.$2,
          ),
        );
        return;
      }

      streamingMessages[assistantIndex] = RagMessage(
        isUser: false,
        text: '',
        citations: retrieved,
        retrievalMs: retrievalMs,
      );
      emit(state.copyWith(messages: List<RagMessage>.of(streamingMessages)));

      final prompt = RagPromptBuilder.buildPrompt(
        question: question,
        retrieved: retrieved,
        // Only pass prior conversation turns on actual follow-ups so small
        // local LLMs (0.6B-1B) don't echo an old topic/language onto a fresh
        // standalone question.
        history: isFollowUp ? history : const <RagHistoryTurn>[],
        languageCode: effectiveLang,
        disableThinking: _engine.name.contains('Qwen3'),
        style: state.answerStyle,
      );

      final activeEngine = RagQueryAnalyzer.isPersonLookup(question) && hasGlossaryFacts
          ? const RetrievalOnlyEngine()
          : _engine;

      final genWatch = Stopwatch()..start();
      final buffer = StringBuffer();
      int? ttftMs;
      var tokenCount = 0;
      await for (final chunk in activeEngine.generate(
        prompt: prompt,
        retrieved: retrieved,
        languageCode: effectiveLang,
      )) {
        if (_cancelRequested) break;
        ttftMs ??= genWatch.elapsedMilliseconds;
        tokenCount++;
        buffer.write(chunk);
        emit(state.copyWith(streamingText: buffer.toString()));
      }
      genWatch.stop();
      final generationMs = genWatch.elapsedMilliseconds;

      final refs = retrieved
          .map((r) => '${r.chapterNumber}.${r.shloka.verseNumber ?? 0}')
          .toList(growable: false);
      final rawAnswer = buffer.toString();
      final finalAnswer = activeEngine.name == 'Retrieval Mode'
          ? rawAnswer
          : RagGuardrails.applyCitationNote(
              rawAnswer,
              retrieved,
              languageCode: effectiveLang,
            );
      streamingMessages[assistantIndex] = RagMessage(
        isUser: false,
        text: finalAnswer,
        citations: retrieved,
        citationRefs: refs,
        retrievalMs: retrievalMs,
        generationMs: generationMs,
        ttftMs: ttftMs,
        tokenCount: tokenCount,
      );

      final nextCache = RagSessionStore.putCache(
        state.answerCache,
        cacheKey,
        CachedRagEntry(
          answer: finalAnswer,
          refs: refs,
          question: question,
          embedding: queryEmbedding?.toList(growable: false),
          retrievalMs: retrievalMs,
          generationMs: generationMs,
        ),
      );
      final saved = RagSessionStore.upsertSession(
        sessions: state.sessions,
        activeId: state.activeSessionId,
        messages: streamingMessages,
      );

      emit(
        state.copyWith(
          isGenerating: false,
          streamingText: '',
          messages: List<RagMessage>.of(streamingMessages),
          sessions: saved.$1,
          activeSessionId: saved.$2,
          answerCache: nextCache,
        ),
      );
    } on Exception catch (e) {
      emit(
        state.copyWith(
          isGenerating: false,
          streamingText: '',
          error: e.toString(),
        ),
      );
    }
  }

  FutureOr<void> _onClearChat(ClearRagChat event, Emitter<RagState> emit) {
    emit(
      state.copyWith(
        messages: const <RagMessage>[],
        clearActiveSession: true,
        streamingText: '',
        error: null,
        answerCache: const <String, CachedRagEntry>{},
      ),
    );
  }

  FutureOr<void> _onNewSession(NewRagSession event, Emitter<RagState> emit) {
    if (state.isGenerating) return null;
    emit(
      state.copyWith(
        messages: const <RagMessage>[],
        clearActiveSession: true,
        streamingText: '',
        error: null,
      ),
    );
  }

  FutureOr<void> _onSelectSession(
    SelectRagSession event,
    Emitter<RagState> emit,
  ) {
    if (state.isGenerating) return null;
    final found = state.sessions.cast<RagSession?>().firstWhere(
          (s) => s?.id == event.sessionId,
          orElse: () => null,
        );
    if (found == null) return null;
    emit(
      state.copyWith(
        activeSessionId: found.id,
        messages: found.messages,
        streamingText: '',
        error: null,
      ),
    );
  }

  FutureOr<void> _onDeleteSession(
    DeleteRagSession event,
    Emitter<RagState> emit,
  ) {
    final deletedSession = state.sessions.cast<RagSession?>().firstWhere(
          (s) => s?.id == event.sessionId,
          orElse: () => null,
        );
    final remaining =
        state.sessions.where((s) => s.id != event.sessionId).toList();
    final deletedActive = state.activeSessionId == event.sessionId;

    Map<String, CachedRagEntry> nextCache = state.answerCache;
    if (remaining.isEmpty) {
      nextCache = const <String, CachedRagEntry>{};
    } else if (deletedSession != null && state.answerCache.isNotEmpty) {
      final deletedQuestions = deletedSession.messages
          .where((m) => m.isUser)
          .map((m) => m.text.trim().toLowerCase())
          .where((q) => q.isNotEmpty)
          .toSet();
      if (deletedQuestions.isNotEmpty) {
        nextCache = Map<String, CachedRagEntry>.from(state.answerCache)
          ..removeWhere((key, entry) {
            final q = (entry.question ?? '').trim().toLowerCase();
            if (deletedQuestions.contains(q)) return true;
            return deletedQuestions.any((dq) => key.contains('|$dq|'));
          });
      }
    }

    emit(
      state.copyWith(
        sessions: remaining,
        clearActiveSession: deletedActive,
        messages: deletedActive ? const <RagMessage>[] : state.messages,
        answerCache: nextCache,
      ),
    );
  }

  Future<void> _onSetLlmEngine(
    SetLlmEngine event,
    Emitter<RagState> emit,
  ) async {
    final prev = _engine;
    _engine = event.engine;
    if (prev is EdgeAiLlmEngine && prev != _engine) {
      await prev.dispose();
    }
    if (_engine is EdgeAiLlmEngine) {
      emit(
        state.copyWith(
          isLoadingModel: true,
          engineName: _engine.name,
          useLocalLlm: event.useLocalLlm,
          selectedModelId: event.modelId ?? state.selectedModelId,
        ),
      );
      try {
        await (_engine as EdgeAiLlmEngine).warmUp();
      } catch (_) {}
      emit(state.copyWith(isLoadingModel: false));
      return;
    }
    emit(
      state.copyWith(
        isLoadingModel: false,
        engineName: _engine.name,
        useLocalLlm: event.useLocalLlm,
        selectedModelId: event.modelId ?? state.selectedModelId,
      ),
    );
  }

  FutureOr<void> _onCancelGeneration(
    CancelRagGeneration event,
    Emitter<RagState> emit,
  ) {
    _cancelRequested = true;
  }

  FutureOr<void> _onSetAnswerStyle(
    SetAnswerStyle event,
    Emitter<RagState> emit,
  ) {
    emit(state.copyWith(answerStyle: event.style));
  }

  Future<void> _onReleaseModelMemory(
    ReleaseModelMemory event,
    Emitter<RagState> emit,
  ) async {
    final engine = _engine;
    if (engine is EdgeAiLlmEngine) {
      await engine.dispose();
    }
    await _embeddingEngine.dispose();
  }

  FutureOr<void> _onSetVoiceSettings(
    SetVoiceSettings event,
    Emitter<RagState> emit,
  ) {
    emit(
      state.copyWith(
        selectedTtsVoice: event.ttsVoice,
        clearTtsVoice: event.clearTtsVoice,
      ),
    );
  }

  Future<void> _onDownloadLocalModel(
    DownloadLocalModel event,
    Emitter<RagState> emit,
  ) async {
    if (state.isDownloadingModel) return;
    emit(
      state.copyWith(
        isDownloadingModel: true,
        downloadProgress: 0,
        downloadingModelId: event.preset.id,
        clearDownloadError: true,
      ),
    );
    try {
      await _modelManager.install(
        event.preset,
        onProgress: (pct) {
          emit(state.copyWith(downloadProgress: pct));
        },
      );
      final best = await _modelManager.bestInstalledModel() ?? event.preset;
      _engine = EdgeAiLlmEngine(modelLabel: best.displayName);
      emit(
        state.copyWith(
          isDownloadingModel: false,
          downloadProgress: 100,
          useLocalLlm: true,
          selectedModelId: best.id,
          engineName: _engine.name,
        ),
      );
    } on Exception catch (e) {
      emit(
        state.copyWith(
          isDownloadingModel: false,
          downloadError: 'Download failed: $e',
        ),
      );
    }
  }

  @override
  RagState? fromJson(Map<String, dynamic> json) => RagState.fromJson(json);

  @override
  Map<String, dynamic>? toJson(RagState state) => state.toJson();
}

Bm25Retriever _buildBm25Index(List<Chapter> chapters) =>
    Bm25Retriever()..indexChapters(chapters);
