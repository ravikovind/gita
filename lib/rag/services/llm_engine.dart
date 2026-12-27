import 'package:gita/rag/models/retrieved_shloka.dart';
import 'package:gita/rag/services/rag_prompt_builder.dart';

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
    final questionMatch = RegExp(
      r'^Current Question:\s*(.+)$',
      multiLine: true,
    ).firstMatch(prompt);
    final rawQuestion = questionMatch?.group(1)?.trim() ?? '';
    final glossaryFacts = rawQuestion.isEmpty
        ? const <String>[]
        : RagPromptBuilder.matchGlossaryFacts(rawQuestion);
    if (glossaryFacts.isNotEmpty) {
      for (final fact in glossaryFacts) {
        buffer.writeln(fact);
      }
      buffer.writeln();
    }
    buffer.writeln(
      languageCode == 'hi'
          ? 'यहाँ सबसे प्रासंगिक/संबंधित श्लोक दिए गए हैं:'
          : 'Here are the most relevant/related shlokas:',
    );
    buffer.writeln();

    for (final item in retrieved) {
      final s = item.shloka;
      final rawMeaning = languageCode == 'hi'
          ? (s.htstma ?? s.htsrsd ?? s.etssa ?? s.etsga ?? '')
          : (s.etssa ?? s.etsga ?? s.englishmeaning ?? '');
      final meaning = _cleanDisplayText(rawMeaning, languageCode: languageCode);
      buffer
        ..writeln('• ${item.citation} — ${item.chapterName}')
        ..writeln(meaning)
        ..writeln();
    }

    yield buffer.toString().trimRight();
  }

  static String _cleanDisplayText(
    String text, {
    required String languageCode,
  }) {
    var out = text.replaceAll('\u00a0', ' ').replaceAll(RegExp(r'\s*\n\s*'), ' ').trim();
    // Strip leading verse markers like "।।2.60।।" or "2.60.".
    out = out.replaceFirst(
      RegExp(r'^[।॥]+\s*\d{1,2}\s*[.।]\s*\d{1,2}\s*[।॥]*\s*'),
      '',
    );
    out = out.replaceFirst(RegExp(r'^\d{1,2}\s*\.\s*\d{1,2}\.?\s*'), '');
    if (languageCode == 'hi') {
      // Remove legacy font '?' used as comma/pause between Hindi clauses.
      out = out.replaceAllMapped(
        RegExp(r'([\u0900-\u097f])\?(?=\s+[\u0900-\u097f])'),
        (m) => '${m.group(1)},',
      );
      out = out.replaceFirst(RegExp(r'[।॥]+\s*$'), '।');
    } else {
      out = out
          .replaceAll(RegExp(r'\bexellent\b'), 'excellent')
          .replaceAll(RegExp(r'\bunconered\b'), 'unconquered')
          .replaceAll(RegExp(r'\bconered\b'), 'conquered');
    }
    return out.trim();
  }
}
