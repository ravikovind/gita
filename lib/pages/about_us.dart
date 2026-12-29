import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/widgets/info_page_widgets.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InfoPageShell(
      title: AppLocalizations.of(context)?.about ?? 'About',
      children: [
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          color: colors.primaryContainer.withValues(alpha: 0.35),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  'ॐ [श्रीमद् भगवद् गीता] ॐ',
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Gita - The Song of The Lord',
                  textAlign: TextAlign.center,
                  style: textTheme.titleSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const InfoSectionCard(
          title: 'About the Bhagavad Gita',
          paragraphs: [
            'The Bhagavad Gita (Sanskrit: भगवद्गीता, lit. "The Song of God") is a 701-verse Hindu scripture that is part of the epic Mahabharata (chapters 23–40 of Bhishma Parva).',
            'Set as a dialogue between Pandava prince Arjuna and his charioteer Lord Krishna on the battlefield of Kurukshetra, it counsels Arjuna to fulfill his duty (Dharma) through selfless action (Nishkama Karma), wisdom, and devotion.',
          ],
        ),
        const InfoSectionCard(
          title: 'About This Application',
          paragraphs: [
            'Bhagavad Gita: Hindi, EN & AI is a free, open-source educational application designed to make this sacred scripture accessible offline to everyone.',
          ],
          bullets: [
            'Complete Text: All 18 chapters and 701 verses in Sanskrit, Hindi, and English.',
            'Commentaries: Detailed explanations from classical and modern scholars.',
            'Offline Access & Bookmarks: Read, search, and save verses anywhere without internet.',
            'Gita AI (Local RAG): Verse-grounded answers with optional on-device semantic search & LLMs.',
            'Voice & Audio: Native speech input and read-aloud support.',
            'Free & Open Source: No ads, no subscriptions, MIT License.',
          ],
        ),
        const InfoSectionCard(
          title: 'Development Team',
          bullets: [
            'Ravi Kovind — Lead Developer (NIT Allahabad, 2021). Mobile & AI app architecture.',
            'Pt. Prashant Tripathi — API & Data Provider. Shared the Bhagavad Gita dataset powering this app.',
          ],
        ),
        const InfoLinkTile(
          icon: LucideIcons.code,
          title: 'Open Source (MIT License)',
          subtitle: 'github.com/ravikovind/gita',
          url: 'https://github.com/ravikovind/gita',
        ),
        const InfoLinkTile(
          icon: LucideIcons.globe,
          title: 'Web App',
          subtitle: 'shrimadbhagavadgita.web.app',
          url: 'https://shrimadbhagavadgita.web.app',
        ),
        const InfoLinkTile(
          icon: LucideIcons.smartphone,
          title: 'Google Play Store',
          subtitle: 'Android (phones, tablets & Android TV)',
          url: 'https://play.google.com/store/apps/details?id=com.gita',
        ),
        const InfoLinkTile(
          icon: LucideIcons.mail,
          title: 'Contact Developer',
          subtitle: 'hey.ravikovind@gmail.com',
          url: 'mailto:hey.ravikovind@gmail.com',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            'Crafted with ❤️ in India 🇮🇳 • © 2026 Bhagavad Gita: Hindi, EN & AI',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
