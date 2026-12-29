import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Launches an external URL or mailto link safely.
Future<void> launchExternalUri(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    // Ignore unsupported platform URI handlers.
  }
}

/// Shared responsive scaffold for About, Privacy, Terms, and Contact pages.
class InfoPageShell extends StatelessWidget {
  const InfoPageShell({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Theme-adaptive Material section card with optional paragraphs and bullets.
class InfoSectionCard extends StatelessWidget {
  const InfoSectionCard({
    super.key,
    required this.title,
    this.paragraphs = const <String>[],
    this.bullets = const <String>[],
    this.trailing,
  });

  final String title;
  final List<String> paragraphs;
  final List<String> bullets;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: colors.surfaceContainerHighest.withValues(alpha: 0.4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.primary,
              ),
            ),
            for (final p in paragraphs) ...[
              const SizedBox(height: 8),
              Text(p, style: textTheme.bodyMedium),
            ],
            for (final b in bullets) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '•  ',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(child: Text(b, style: textTheme.bodyMedium)),
                ],
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(height: 10),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Clickable link tile using [launchExternalUri].
class InfoLinkTile extends StatelessWidget {
  const InfoLinkTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.url,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(LucideIcons.external_link, size: 16),
        onTap: () => launchExternalUri(url),
      ),
    );
  }
}

/// Expandable FAQ section covering Gita AI modes, models, privacy, and usage.
class GitaFaqsExpansionTile extends StatelessWidget {
  const GitaFaqsExpansionTile({super.key});

  static const List<({String q, String a})> _faqs = [
    (
      q: 'What is Gita AI and how does it work?',
      a: 'Gita AI combines local Retrieval-Augmented Generation (RAG) across all 18 chapters (701 shlokas), 1,465 glossary entries, and 203 synonym groups with optional on-device language models to answer questions with verified [BG chapter.verse] citations.',
    ),
    (
      q: 'Which modes exist and when should I use each?',
      a: '1) Instant Retrieval Mode (0 MB download, ~1ms): Best for fast, exact shloka, character, and topic lookup on any device.\n'
          '2) Smart Semantic Search (EmbeddingGemma-2, 210–310 MB): Understands meaning & paraphrases even when your exact words are not in the verse.\n'
          '3) Local AI / Small LLM (271 MB–3.1 GB): Writes natural conversational summaries grounded in the retrieved shlokas.',
    ),
    (
      q: 'What is the difference between Embedding Models and AI Models?',
      a: 'Embedding Models (EmbeddingGemma 2) power Step 1 — finding the most relevant verses by meaning. AI Models (Small LLMs) power Step 2 — reading those verses and writing a natural explanation. You can use Retrieval Mode with or without either download.',
    ),
    (
      q: 'Which AI model should I download for my device?',
      a: '• 2GB+ RAM: SmolLM2 360M (~271 MB, fastest English) or Qwen3 0.6B (~400 MB, English + Hindi).\n'
          '• 3GB+ RAM: Google Gemma 3 1B (LiteRT-LM ~550 MB or GGUF ~806 MB) or Meta Llama 3.2 1B (~808 MB).\n'
          '• 4GB–6GB+ RAM: Qwen3 1.7B (~1.28 GB, strong EN + HI) or Google Gemma 4 E2B (LiteRT-LM ~1.9 GB / GGUF ~3.1 GB, highest quality).\n'
          'If multiple models are downloaded, the app automatically picks the best one on startup.',
    ),
    (
      q: 'Why does the first AI answer take longer after opening the app?',
      a: 'The very first question after launch loads the local AI model into RAM/GPU (cold start). Subsequent answers are faster, and repeated or similar questions hit the local Semantic Cache instantly.',
    ),
    (
      q: 'Does Gita AI work offline and is my chat private?',
      a: 'Yes. Once a model is downloaded, verse search, AI generation, conversation history, and cached answers run and stay 100% locally on your device. Your questions are never sent to our servers.',
    ),
    (
      q: 'Why might an AI answer differ slightly from a verse?',
      a: 'Small on-device models can occasionally paraphrase or misread nuances. Always tap "Sources" below an answer to read the original Sanskrit, Hindi, and English shloka directly.',
    ),
    (
      q: 'How do Voice Input and Read Aloud work?',
      a: 'Both use your device or browser native speech-to-text and text-to-speech engines. Microphone permission is only requested when you tap the mic button, and audio is never recorded or uploaded by us.',
    ),
    (
      q: 'How do I clear cached answers or remove downloaded models?',
      a: 'Deleting a conversation in Ask Gita automatically clears its cached answers. To free storage space, open Settings → Smart Search & Local AI and tap the delete icon on any downloaded model.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ExpansionTile(
      title: const Text('FAQs'),
      subtitle: const Text('Modes, model selection, offline privacy & tips'),
      childrenPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      children: _faqs
          .map(
            (faq) => ExpansionTile(
              title: Text(
                faq.q,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(faq.a, style: textTheme.bodyMedium),
                ),
              ],
            ),
          )
          .toList(),
    );
  }
}
