part of 'rag_bloc.dart';

class RagMessage extends Equatable {
  const RagMessage({
    required this.isUser,
    required this.text,
    this.citations = const <RetrievedShloka>[],
    this.retrievalMs,
    this.generationMs,
    this.ttftMs,
    this.tokenCount,
  });

  final bool isUser;
  final String text;
  final List<RetrievedShloka> citations;
  final int? retrievalMs;
  final int? generationMs;
  final int? ttftMs;
  final int? tokenCount;

  RagMessage copyWith({
    bool? isUser,
    String? text,
    List<RetrievedShloka>? citations,
    int? retrievalMs,
    int? generationMs,
    int? ttftMs,
    int? tokenCount,
  }) =>
      RagMessage(
        isUser: isUser ?? this.isUser,
        text: text ?? this.text,
        citations: citations ?? this.citations,
        retrievalMs: retrievalMs ?? this.retrievalMs,
        generationMs: generationMs ?? this.generationMs,
        ttftMs: ttftMs ?? this.ttftMs,
        tokenCount: tokenCount ?? this.tokenCount,
      );

  @override
  List<Object?> get props => [
        isUser,
        text,
        citations,
        retrievalMs,
        generationMs,
        ttftMs,
        tokenCount,
      ];
}

class CachedRagEntry extends Equatable {
  const CachedRagEntry({
    required this.answer,
    required this.refs,
    this.retrievalMs,
    this.generationMs,
  });

  final String answer;
  final List<String> refs;
  final int? retrievalMs;
  final int? generationMs;

  factory CachedRagEntry.fromJson(Map<String, dynamic> json) => CachedRagEntry(
        answer: json['answer'] as String? ?? '',
        refs: (json['refs'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const <String>[],
        retrievalMs: json['retrievalMs'] as int?,
        generationMs: json['generationMs'] as int?,
      );

  Map<String, dynamic> toJson() => {
        'answer': answer,
        'refs': refs,
        if (retrievalMs != null) 'retrievalMs': retrievalMs,
        if (generationMs != null) 'generationMs': generationMs,
      };

  @override
  List<Object?> get props => [answer, refs, retrievalMs, generationMs];
}

class RagState extends Equatable {
  const RagState({
    this.isIndexed = false,
    this.isIndexing = false,
    this.hasVectorIndex = false,
    this.isGenerating = false,
    this.isDownloadingModel = false,
    this.downloadProgress = 0,
    this.downloadingModelId,
    this.downloadError,
    this.useLocalLlm = false,
    this.selectedModelId = 'Qwen3-0.6B-Q4_K_M.gguf',
    this.selectedTtsVoice,
    this.answerStyle = RagAnswerStyle.concise,
    this.engineName = 'Retrieval Mode',
    this.messages = const <RagMessage>[],
    this.answerCache = const <String, CachedRagEntry>{},
    this.error,
  });

  final bool isIndexed;
  final bool isIndexing;
  final bool hasVectorIndex;
  final bool isGenerating;
  final bool isDownloadingModel;
  final int downloadProgress;
  final String? downloadingModelId;
  final String? downloadError;
  final bool useLocalLlm;
  final String selectedModelId;
  final Map<String, String>? selectedTtsVoice;
  final RagAnswerStyle answerStyle;
  final String engineName;
  final List<RagMessage> messages;
  final Map<String, CachedRagEntry> answerCache;
  final String? error;

  RagState copyWith({
    bool? isIndexed,
    bool? isIndexing,
    bool? hasVectorIndex,
    bool? isGenerating,
    bool? isDownloadingModel,
    int? downloadProgress,
    String? downloadingModelId,
    String? downloadError,
    bool clearDownloadError = false,
    bool? useLocalLlm,
    String? selectedModelId,
    Map<String, String>? selectedTtsVoice,
    bool clearTtsVoice = false,
    RagAnswerStyle? answerStyle,
    String? engineName,
    List<RagMessage>? messages,
    Map<String, CachedRagEntry>? answerCache,
    String? error,
  }) =>
      RagState(
        isIndexed: isIndexed ?? this.isIndexed,
        isIndexing: isIndexing ?? this.isIndexing,
        hasVectorIndex: hasVectorIndex ?? this.hasVectorIndex,
        isGenerating: isGenerating ?? this.isGenerating,
        isDownloadingModel: isDownloadingModel ?? this.isDownloadingModel,
        downloadProgress: downloadProgress ?? this.downloadProgress,
        downloadingModelId: downloadingModelId ?? this.downloadingModelId,
        downloadError:
            clearDownloadError ? null : (downloadError ?? this.downloadError),
        useLocalLlm: useLocalLlm ?? this.useLocalLlm,
        selectedModelId: selectedModelId ?? this.selectedModelId,
        selectedTtsVoice:
            clearTtsVoice ? null : (selectedTtsVoice ?? this.selectedTtsVoice),
        answerStyle: answerStyle ?? this.answerStyle,
        engineName: engineName ?? this.engineName,
        messages: messages ?? this.messages,
        answerCache: answerCache ?? this.answerCache,
        error: error,
      );

  factory RagState.fromJson(Map<String, dynamic> json) {
    final rawCache = json['answerCache'] as Map<String, dynamic>? ?? const {};
    final rawVoice = json['selectedTtsVoice'] as Map<String, dynamic>?;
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
        'answerCache': answerCache.map((k, v) => MapEntry(k, v.toJson())),
      };

  @override
  List<Object?> get props => [
        isIndexed,
        isIndexing,
        hasVectorIndex,
        isGenerating,
        isDownloadingModel,
        downloadProgress,
        downloadingModelId,
        downloadError,
        useLocalLlm,
        selectedModelId,
        selectedTtsVoice,
        answerStyle,
        engineName,
        messages,
        answerCache,
        error,
      ];
}
