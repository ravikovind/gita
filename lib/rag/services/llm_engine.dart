import 'package:gita/rag/models/retrieved_shloka.dart';

/// Abstraction for local answer generation backends.
///
/// Phase 2 ships [RetrievalOnlyEngine] (zero model download, works everywhere).
/// Phase 4 plugs in `flutter_edge_ai` + `flutter_edge_ai_llama` behind this
/// interface without changing `RagBloc` or the UI.
abstract class LlmEngine {
  /// Human-readable name shown in the UI badge (e.g. `Retrieval Mode`).
  String get name;

  /// Whether the engine is initialized and ready to generate answers.
  bool get isReady;

  /// Generates a response stream given [prompt] and [retrieved] shlokas.
  Stream<String> generate({
    required String prompt,
    required List<RetrievedShloka> retrieved,
    String languageCode = 'en',
  });
}

/// Offline fallback engine that formats retrieved shlokas directly with
/// citations when no local LLM weights are loaded.
class RetrievalOnlyEngine implements LlmEngine {
  const RetrievalOnlyEngine();

  @override
  String get name => 'Retrieval Mode';

  @override
  bool get isReady => true;

  @override
  Stream<String> generate({
    required String prompt,
    required List<RetrievedShloka> retrieved,
    String languageCode = 'en',
  }) async* {
    if (retrieved.isEmpty) {
      yield languageCode == 'hi'
          ? 'इस प्रश्न से मेल खाने वाला कोई श्लोक नहीं मिला। कृपया अलग शब्दों या अध्याय.श्लोक (जैसे 2.47) से पूछें।'
          : 'No matching shlokas were found. Try different keywords or a verse reference like 2.47.';
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln(
      languageCode == 'hi'
          ? 'यहाँ सबसे प्रासंगिक श्लोक दिए गए हैं:'
          : 'Here are the most relevant shlokas:',
    );
    buffer.writeln();

    for (final item in retrieved) {
      final s = item.shloka;
      final meaning = languageCode == 'hi'
          ? (s.htsrsd ?? s.htstma ?? s.etsga ?? '')
          : (s.etsga ?? s.etssa ?? s.englishmeaning ?? '');
      buffer
        ..writeln('• ${item.citation} — ${item.chapterName}')
        ..writeln(meaning.trim())
        ..writeln();
    }

    yield buffer.toString().trimRight();
  }
}
