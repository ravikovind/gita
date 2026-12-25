import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:gita/rag/models/retrieved_shloka.dart';
import 'package:gita/rag/services/llm_engine.dart';

/// On-device small LLM engine backed by `flutter_edge_ai` + `llama.cpp`.
///
/// Reuses the loaded model instance across queries so subsequent answers
/// avoid cold-loading weights from disk.
class EdgeAiLlmEngine implements LlmEngine {
  EdgeAiLlmEngine({
    this.modelLabel = 'Local LLM',
    this.maxTokens = 1536,
    this.maxOutputTokens = 320,
  });

  final String modelLabel;
  final int maxTokens;
  final int maxOutputTokens;

  InferenceModel? _cachedModel;

  @override
  String get name => modelLabel;

  @override
  bool get isReady => FlutterEdgeAi.hasActiveModel();

  Future<InferenceModel> _getOrOpenModel() async {
    final isAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final useCpu = isAndroid && !modelLabel.contains('LiteRT-LM');
    return _cachedModel ??= await FlutterEdgeAi.getActiveModel(
      maxTokens: maxTokens,
      preferredBackend: useCpu ? PreferredBackend.cpu : PreferredBackend.gpu,
    );
  }

  Future<void> warmUp() async {
    await _getOrOpenModel();
  }

  Future<void> dispose() async {
    final model = _cachedModel;
    _cachedModel = null;
    if (model != null) {
      await model.close();
    }
  }

  @override
  Stream<String> generate({
    required String prompt,
    required List<RetrievedShloka> retrieved,
    String languageCode = 'en',
  }) async* {
    final model = await _getOrOpenModel();
    final chat = await model.openChat(
      maxOutputTokens: maxOutputTokens,
      temperature: 0.2,
      topK: 40,
      topP: 0.9,
    );
    await chat.addQueryChunk(
      Message.text(text: prompt, isUser: true),
    );
    await for (final response in chat.generateChatResponseAsync()) {
      if (response is TextResponse) {
        yield response.token;
      }
    }
  }
}
