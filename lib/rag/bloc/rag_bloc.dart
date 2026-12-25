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
import 'package:gita/rag/services/rag_prompt_builder.dart';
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
        _embeddingEngine = embeddingEngine ?? const EdgeAiEmbeddingEngine(),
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
  }

  static const int _maxCacheEntries = 50;
  static const int _maxSessions = 20;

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
      final built = await foundation.compute(_buildBm25Index, event.chapters);
      _retriever = built;
      await _tryLoadVectorAsset();
      _hybrid = HybridRetriever(bm25: _retriever, vector: _vector);
      await _restoreLocalLlmIfInstalled();
      final hydratedSessions = state.sessions
          .map(
            (s) => s.copyWith(
              messages: s.messages
                  .map(
                    (m) => m.citations.isEmpty && m.citationRefs.isNotEmpty
                        ? m.copyWith(
                            citations: _resolveCitations(m.citationRefs),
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
          sessions: hydratedSessions,
          messages: active?.messages ?? state.messages,
        ),
      );
    } on Exception catch (e) {
      emit(state.copyWith(isIndexing: false, error: e.toString()));
    }
  }

  Future<void> _restoreLocalLlmIfInstalled() async {
    if (!state.useLocalLlm) return;
    final preset = EdgeAiModelPreset.presets.firstWhere(
      (p) => p.id == state.selectedModelId,
      orElse: () => EdgeAiModelPreset.qwen3Fast,
    );
    try {
      final installed = await _modelManager.isInstalled(preset);
      if (installed) {
        final llm = EdgeAiLlmEngine(modelLabel: preset.displayName);
        _engine = llm;
        unawaited(llm.warmUp().catchError((_) {}));
      }
    } catch (_) {
      // Keep RetrievalOnlyEngine if EdgeAI runtime isn't ready.
    }
  }

  Future<void> _tryLoadVectorAsset() async {
    if (_vector.isLoaded) return;
    try {
      final data = await rootBundle.load('gita/embeddings.bin');
      _vector.loadFromBytes(Uint8List.sublistView(data));
    } catch (_) {
      // Optional asset: falls back cleanly to BM25 when not yet generated.
    }
  }

  Future<void> _onAskGita(AskGita event, Emitter<RagState> emit) async {
    final question = event.question.trim();
    if (question.isEmpty || state.isGenerating) return;

    final userMessage = RagMessage(isUser: true, text: question);
    final updatedMessages = <RagMessage>[...state.messages, userMessage];

    final effectiveLang = _detectQuestionLanguage(
      question,
      fallback: event.languageCode,
    );
    final history = _extractRecentHistory(state.messages, limit: 3);
    final cacheKey = _cacheKey(
      engineName: _engine.name,
      languageCode: effectiveLang,
      style: state.answerStyle,
      history: history,
      question: question,
    );
    final cached = state.answerCache[cacheKey];
    if (cached != null) {
      final citations = _resolveCitations(cached.refs);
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
      final saved = _upsertSession(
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
      final retrievalQuery = history.isNotEmpty && question.split(' ').length <= 4
          ? '${history.last.question} $question'
          : question;
      Float32List? queryEmbedding;
      if (_vector.isLoaded && _embeddingEngine.isReady) {
        queryEmbedding = await _embeddingEngine.embedQuery(retrievalQuery);
      }
      final topK = _engine.name == 'Retrieval Mode' ? 4 : 2;
      final retrieved = _hybrid.search(
        retrievalQuery,
        queryEmbedding: queryEmbedding,
        topK: topK,
      );
      retrievalWatch.stop();
      final retrievalMs = retrievalWatch.elapsedMilliseconds;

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
        history: history,
        languageCode: effectiveLang,
        disableThinking: _engine.name.contains('Qwen3'),
        style: state.answerStyle,
      );

      final genWatch = Stopwatch()..start();
      final buffer = StringBuffer();
      int? ttftMs;
      var tokenCount = 0;
      await for (final chunk in _engine.generate(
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
      streamingMessages[assistantIndex] = RagMessage(
        isUser: false,
        text: buffer.toString(),
        citations: retrieved,
        citationRefs: refs,
        retrievalMs: retrievalMs,
        generationMs: generationMs,
        ttftMs: ttftMs,
        tokenCount: tokenCount,
      );

      final nextCache = _putCache(
        state.answerCache,
        cacheKey,
        CachedRagEntry(
          answer: buffer.toString(),
          refs: refs,
          retrievalMs: retrievalMs,
          generationMs: generationMs,
        ),
      );
      final saved = _upsertSession(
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

  List<RetrievedShloka> _resolveCitations(List<String> refs) {
    final resolved = <RetrievedShloka>[];
    for (final ref in refs) {
      final parts = ref.split('.');
      if (parts.length != 2) continue;
      final ch = int.tryParse(parts[0]);
      final v = int.tryParse(parts[1]);
      if (ch == null || v == null) continue;
      final item = _retriever.getByReference(ch, v);
      if (item != null) resolved.add(item);
    }
    return resolved;
  }

  static String _detectQuestionLanguage(
    String question, {
    required String fallback,
  }) {
    if (RegExp(r'[\u0900-\u097f]').hasMatch(question)) {
      return 'hi';
    }
    if (RegExp(r'[a-zA-Z]').hasMatch(question)) {
      return 'en';
    }
    return fallback;
  }

  static List<RagHistoryTurn> _extractRecentHistory(
    List<RagMessage> messages, {
    int limit = 3,
  }) {
    final turns = <RagHistoryTurn>[];
    for (var i = 0; i + 1 < messages.length; i++) {
      final userMsg = messages[i];
      final assistantMsg = messages[i + 1];
      if (userMsg.isUser &&
          !assistantMsg.isUser &&
          assistantMsg.text.trim().isNotEmpty) {
        turns.add((question: userMsg.text, answer: assistantMsg.text));
        i++;
      }
    }
    if (turns.length <= limit) return turns;
    return turns.sublist(turns.length - limit);
  }

  static String _cacheKey({
    required String engineName,
    required String languageCode,
    required RagAnswerStyle style,
    required List<RagHistoryTurn> history,
    required String question,
  }) {
    final prevQ = history.isEmpty ? '' : history.last.question.toLowerCase();
    return '$engineName|$languageCode|${style.name}|$prevQ|${question.toLowerCase()}';
  }

  static Map<String, CachedRagEntry> _putCache(
    Map<String, CachedRagEntry> current,
    String key,
    CachedRagEntry entry,
  ) {
    final next = <String, CachedRagEntry>{...current}..remove(key);
    next[key] = entry;
    while (next.length > _maxCacheEntries) {
      next.remove(next.keys.first);
    }
    return next;
  }

  FutureOr<void> _onClearChat(ClearRagChat event, Emitter<RagState> emit) {
    emit(
      state.copyWith(
        messages: const <RagMessage>[],
        clearActiveSession: true,
        streamingText: '',
        error: null,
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
    final remaining =
        state.sessions.where((s) => s.id != event.sessionId).toList();
    final deletedActive = state.activeSessionId == event.sessionId;
    emit(
      state.copyWith(
        sessions: remaining,
        clearActiveSession: deletedActive,
        messages: deletedActive ? const <RagMessage>[] : state.messages,
      ),
    );
  }

  static (List<RagSession>, String) _upsertSession({
    required List<RagSession> sessions,
    required String? activeId,
    required List<RagMessage> messages,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = activeId ?? '$now';
    final firstUser = messages.cast<RagMessage?>().firstWhere(
          (m) => m?.isUser ?? false,
          orElse: () => null,
        );
    final rawTitle = firstUser?.text.trim() ?? 'New Chat';
    final title =
        rawTitle.length > 42 ? '${rawTitle.substring(0, 42)}...' : rawTitle;

    final updated = RagSession(
      id: id,
      title: title,
      updatedAtMs: now,
      messages: List<RagMessage>.of(messages),
    );

    final next = <RagSession>[
      updated,
      ...sessions.where((s) => s.id != id),
    ];
    if (next.length > _maxSessions) {
      next.removeRange(_maxSessions, next.length);
    }
    return (next, id);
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
      _engine = EdgeAiLlmEngine(modelLabel: event.preset.displayName);
      emit(
        state.copyWith(
          isDownloadingModel: false,
          downloadProgress: 100,
          useLocalLlm: true,
          selectedModelId: event.preset.id,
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
