part of 'rag_bloc.dart';

sealed class RagEvent extends Equatable {
  const RagEvent();

  @override
  List<Object?> get props => [];
}

class IndexGita extends RagEvent {
  const IndexGita(this.chapters);

  final List<Chapter> chapters;

  @override
  List<Object?> get props => [chapters];
}

class AskGita extends RagEvent {
  const AskGita({
    required this.question,
    this.languageCode = 'en',
  });

  final String question;
  final String languageCode;

  @override
  List<Object?> get props => [question, languageCode];
}

class ClearRagChat extends RagEvent {
  const ClearRagChat();
}

class NewRagSession extends RagEvent {
  const NewRagSession();
}

class SelectRagSession extends RagEvent {
  const SelectRagSession(this.sessionId);

  final String sessionId;

  @override
  List<Object?> get props => [sessionId];
}

class DeleteRagSession extends RagEvent {
  const DeleteRagSession(this.sessionId);

  final String sessionId;

  @override
  List<Object?> get props => [sessionId];
}

class RestoreBestLocalLlm extends RagEvent {
  const RestoreBestLocalLlm();
}

class SetLlmEngine extends RagEvent {
  const SetLlmEngine(
    this.engine, {
    this.useLocalLlm = false,
    this.modelId,
  });

  final LlmEngine engine;
  final bool useLocalLlm;
  final String? modelId;

  @override
  List<Object?> get props => [engine, useLocalLlm, modelId];
}

class DownloadLocalModel extends RagEvent {
  const DownloadLocalModel(this.preset);

  final EdgeAiModelPreset preset;

  @override
  List<Object?> get props => [preset];
}

class CancelRagGeneration extends RagEvent {
  const CancelRagGeneration();
}

class SetAnswerStyle extends RagEvent {
  const SetAnswerStyle(this.style);

  final RagAnswerStyle style;

  @override
  List<Object?> get props => [style];
}

class ReleaseModelMemory extends RagEvent {
  const ReleaseModelMemory();
}

class SetVoiceSettings extends RagEvent {
  const SetVoiceSettings({
    this.ttsVoice,
    this.clearTtsVoice = false,
  });

  final Map<String, String>? ttsVoice;
  final bool clearTtsVoice;

  @override
  List<Object?> get props => [ttsVoice, clearTtsVoice];
}
