part of 'rag_bloc.dart';

class RagMessage extends Equatable {
  const RagMessage({
    required this.isUser,
    required this.text,
    this.citations = const <RetrievedShloka>[],
    this.citationRefs = const <String>[],
    this.retrievalMs,
    this.generationMs,
    this.ttftMs,
    this.tokenCount,
  });

  final bool isUser;
  final String text;
  final List<RetrievedShloka> citations;
  final List<String> citationRefs;
  final int? retrievalMs;
  final int? generationMs;
  final int? ttftMs;
  final int? tokenCount;

  RagMessage copyWith({
    bool? isUser,
    String? text,
    List<RetrievedShloka>? citations,
    List<String>? citationRefs,
    int? retrievalMs,
    int? generationMs,
    int? ttftMs,
    int? tokenCount,
  }) =>
      RagMessage(
        isUser: isUser ?? this.isUser,
        text: text ?? this.text,
        citations: citations ?? this.citations,
        citationRefs: citationRefs ?? this.citationRefs,
        retrievalMs: retrievalMs ?? this.retrievalMs,
        generationMs: generationMs ?? this.generationMs,
        ttftMs: ttftMs ?? this.ttftMs,
        tokenCount: tokenCount ?? this.tokenCount,
      );

  factory RagMessage.fromJson(Map<String, dynamic> json) => RagMessage(
        isUser: json['isUser'] as bool? ?? false,
        text: json['text'] as String? ?? '',
        citationRefs: (json['citationRefs'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const <String>[],
        retrievalMs: json['retrievalMs'] as int?,
        generationMs: json['generationMs'] as int?,
        ttftMs: json['ttftMs'] as int?,
        tokenCount: json['tokenCount'] as int?,
      );

  Map<String, dynamic> toJson() {
    final refs = citationRefs.isNotEmpty
        ? citationRefs
        : citations
            .map((r) => '${r.chapterNumber}.${r.shloka.verseNumber ?? 0}')
            .toList(growable: false);
    return {
      'isUser': isUser,
      'text': text,
      if (refs.isNotEmpty) 'citationRefs': refs,
      if (retrievalMs != null) 'retrievalMs': retrievalMs,
      if (generationMs != null) 'generationMs': generationMs,
      if (ttftMs != null) 'ttftMs': ttftMs,
      if (tokenCount != null) 'tokenCount': tokenCount,
    };
  }

  @override
  List<Object?> get props => [
        isUser,
        text,
        citations,
        citationRefs,
        retrievalMs,
        generationMs,
        ttftMs,
        tokenCount,
      ];
}

class RagSession extends Equatable {
  const RagSession({
    required this.id,
    required this.title,
    required this.updatedAtMs,
    this.messages = const <RagMessage>[],
  });

  final String id;
  final String title;
  final int updatedAtMs;
  final List<RagMessage> messages;

  RagSession copyWith({
    String? id,
    String? title,
    int? updatedAtMs,
    List<RagMessage>? messages,
  }) =>
      RagSession(
        id: id ?? this.id,
        title: title ?? this.title,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
        messages: messages ?? this.messages,
      );

  factory RagSession.fromJson(Map<String, dynamic> json) => RagSession(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? 'New Chat',
        updatedAtMs: json['updatedAtMs'] as int? ?? 0,
        messages: (json['messages'] as List<dynamic>?)
                ?.map((e) => RagMessage.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const <RagMessage>[],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'updatedAtMs': updatedAtMs,
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  @override
  List<Object?> get props => [id, title, updatedAtMs, messages];
}

class CachedRagEntry extends Equatable {
  const CachedRagEntry({
    required this.answer,
    required this.refs,
    this.question,
    this.embedding,
    this.retrievalMs,
    this.generationMs,
  });

  final String answer;
  final List<String> refs;
  final String? question;
  final List<double>? embedding;
  final int? retrievalMs;
  final int? generationMs;

  factory CachedRagEntry.fromJson(Map<String, dynamic> json) => CachedRagEntry(
        answer: json['answer'] as String? ?? '',
        refs: (json['refs'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const <String>[],
        question: json['question'] as String?,
        embedding: (json['embedding'] as List<dynamic>?)
            ?.map((e) => (e as num).toDouble())
            .toList(growable: false),
        retrievalMs: json['retrievalMs'] as int?,
        generationMs: json['generationMs'] as int?,
      );

  Map<String, dynamic> toJson() => {
        'answer': answer,
        'refs': refs,
        if (question != null) 'question': question,
        if (embedding != null) 'embedding': embedding,
        if (retrievalMs != null) 'retrievalMs': retrievalMs,
        if (generationMs != null) 'generationMs': generationMs,
      };

  @override
  List<Object?> get props => [
        answer,
        refs,
        question,
        embedding,
        retrievalMs,
        generationMs,
      ];
}

class RagState extends Equatable {
  const RagState({
    this.isIndexed = false,
    this.isIndexing = false,
    this.hasVectorIndex = false,
    this.isGenerating = false,
    this.isLoadingModel = false,
    this.isDownloadingModel = false,
    this.downloadProgress = 0,
    this.downloadingModelId,
    this.downloadError,
    this.streamingText = '',
    this.useLocalLlm = false,
    this.selectedModelId = 'Qwen3-0.6B-Q4_K_M.gguf',
    this.selectedTtsVoice,
    this.answerStyle = RagAnswerStyle.concise,
    this.engineName = 'Retrieval Mode',
    this.messages = const <RagMessage>[],
    this.sessions = const <RagSession>[],
    this.activeSessionId,
    this.answerCache = const <String, CachedRagEntry>{},
    this.error,
  });

  final bool isIndexed;
  final bool isIndexing;
  final bool hasVectorIndex;
  final bool isGenerating;
  final bool isLoadingModel;
  final bool isDownloadingModel;
  final int downloadProgress;
  final String? downloadingModelId;
  final String? downloadError;
  final String streamingText;
  final bool useLocalLlm;
  final String selectedModelId;
  final Map<String, String>? selectedTtsVoice;
  final RagAnswerStyle answerStyle;
  final String engineName;
  final List<RagMessage> messages;
  final List<RagSession> sessions;
  final String? activeSessionId;
  final Map<String, CachedRagEntry> answerCache;
  final String? error;

  RagState copyWith({
    bool? isIndexed,
    bool? isIndexing,
    bool? hasVectorIndex,
    bool? isGenerating,
    bool? isLoadingModel,
    bool? isDownloadingModel,
    int? downloadProgress,
    String? downloadingModelId,
    String? downloadError,
    bool clearDownloadError = false,
    String? streamingText,
    bool? useLocalLlm,
    String? selectedModelId,
    Map<String, String>? selectedTtsVoice,
    bool clearTtsVoice = false,
    RagAnswerStyle? answerStyle,
    String? engineName,
    List<RagMessage>? messages,
    List<RagSession>? sessions,
    String? activeSessionId,
    bool clearActiveSession = false,
    Map<String, CachedRagEntry>? answerCache,
    String? error,
  }) =>
      RagState(
        isIndexed: isIndexed ?? this.isIndexed,
        isIndexing: isIndexing ?? this.isIndexing,
        hasVectorIndex: hasVectorIndex ?? this.hasVectorIndex,
        isGenerating: isGenerating ?? this.isGenerating,
        isLoadingModel: isLoadingModel ?? this.isLoadingModel,
        isDownloadingModel: isDownloadingModel ?? this.isDownloadingModel,
        downloadProgress: downloadProgress ?? this.downloadProgress,
        downloadingModelId: downloadingModelId ?? this.downloadingModelId,
        downloadError:
            clearDownloadError ? null : (downloadError ?? this.downloadError),
        streamingText: streamingText ?? this.streamingText,
        useLocalLlm: useLocalLlm ?? this.useLocalLlm,
        selectedModelId: selectedModelId ?? this.selectedModelId,
        selectedTtsVoice:
            clearTtsVoice ? null : (selectedTtsVoice ?? this.selectedTtsVoice),
        answerStyle: answerStyle ?? this.answerStyle,
        engineName: engineName ?? this.engineName,
        messages: messages ?? this.messages,
        sessions: sessions ?? this.sessions,
        activeSessionId: clearActiveSession
            ? null
            : (activeSessionId ?? this.activeSessionId),
        answerCache: answerCache ?? this.answerCache,
        error: error,
      );

  factory RagState.fromJson(Map<String, dynamic> json) {
    final rawCache = json['answerCache'] as Map<String, dynamic>? ?? const {};
    final rawVoice = json['selectedTtsVoice'] as Map<String, dynamic>?;
    final sessions = (json['sessions'] as List<dynamic>?)
            ?.map((e) => RagSession.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <RagSession>[];
    final activeId = json['activeSessionId'] as String?;
    final activeSession = activeId == null
        ? null
        : sessions.cast<RagSession?>().firstWhere(
              (s) => s?.id == activeId,
              orElse: () => null,
            );

    return RagState(
      useLocalLlm: json['useLocalLlm'] as bool? ?? false,
      selectedModelId:
          json['selectedModelId'] as String? ?? 'Qwen3-0.6B-Q4_K_M.gguf',
      selectedTtsVoice: rawVoice?.map(
        (k, v) => MapEntry(k, v.toString()),
      ),
      answerStyle: RagAnswerStyle.values.firstWhere(
        (s) => s.name == json['answerStyle'],
        orElse: () => RagAnswerStyle.concise,
      ),
      sessions: sessions,
      activeSessionId: activeSession?.id,
      messages: activeSession?.messages ?? const <RagMessage>[],
      answerCache: rawCache.map(
        (key, value) => MapEntry(
          key,
          CachedRagEntry.fromJson(value as Map<String, dynamic>),
        ),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'useLocalLlm': useLocalLlm,
        'selectedModelId': selectedModelId,
        if (selectedTtsVoice != null) 'selectedTtsVoice': selectedTtsVoice,
        'answerStyle': answerStyle.name,
        'sessions': sessions.map((s) => s.toJson()).toList(),
        if (activeSessionId != null) 'activeSessionId': activeSessionId,
        'answerCache': answerCache.map((k, v) => MapEntry(k, v.toJson())),
      };

  @override
  List<Object?> get props => [
        isIndexed,
        isIndexing,
        hasVectorIndex,
        isGenerating,
        isLoadingModel,
        isDownloadingModel,
        downloadProgress,
        downloadingModelId,
        downloadError,
        streamingText,
        useLocalLlm,
        selectedModelId,
        selectedTtsVoice,
        answerStyle,
        engineName,
        messages,
        sessions,
        activeSessionId,
        answerCache,
        error,
      ];
}
