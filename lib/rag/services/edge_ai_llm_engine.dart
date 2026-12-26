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
    this.maxTokens = 2048,
    this.maxOutputTokens = 384,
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
    var insideThink = false;
    var pending = '';
    await for (final response in chat.generateChatResponseAsync()) {
      if (response is! TextResponse) continue;
      pending += response.token;

      while (pending.isNotEmpty) {
        if (insideThink) {
          final endIdx = pending.indexOf('</think>');
          if (endIdx == -1) {
            pending = '';
            break;
          }
          pending = pending.substring(endIdx + '</think>'.length);
          insideThink = false;
          continue;
        }
        final startIdx = pending.indexOf('<think>');
        if (startIdx == -1) {
          // Hold back a short suffix in case "<think>" splits across chunks.
          const holdback = 7;
          if (pending.length > holdback) {
            yield pending.substring(0, pending.length - holdback);
            pending = pending.substring(pending.length - holdback);
          }
          break;
        }
        if (startIdx > 0) {
          yield pending.substring(0, startIdx);
        }
        pending = pending.substring(startIdx + '<think>'.length);
        insideThink = true;
      }
    }
    if (!insideThink && pending.isNotEmpty) {
      yield pending;
    }
  }
}
