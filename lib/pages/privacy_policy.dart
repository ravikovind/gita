import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/widgets/info_page_widgets.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return InfoPageShell(
      title: AppLocalizations.of(context)?.privacyPolicy ?? 'Privacy Policy',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Last updated: December 26, 2026 • JoiAmore (Ravi Kovind) • com.gita',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
        ),
        const InfoSectionCard(
          title: 'Personal Data',
          paragraphs: [
            'We do not collect any personally identifiable information from users of Bhagavad Gita: Hindi, EN & AI (com.gita). We never ask for, access, or store names, email addresses, or phone numbers.',
          ],
        ),
        const InfoSectionCard(
          title: 'On-Device AI & Local RAG',
          bullets: [
            'Local Processing: Verse search (BM25/vector), AI inference, chat history, and cached answers run and remain locally on your device. Your questions are never sent to our servers.',
            'Optional Model Downloads: If you download an on-device AI or embedding model, weights are fetched directly from third-party hosts (such as Hugging Face) under their respective policies.',
            'Web Platform: Uses fast local scripture retrieval without sending queries to external AI APIs.',
          ],
        ),
        const InfoSectionCard(
          title: 'Voice Input & Read Aloud',
          paragraphs: [
            'Voice input and Read Aloud use your device or browser native speech engines. Microphone permission is optional and only requested when you tap the mic button. Audio is never recorded or uploaded by us.',
          ],
        ),
        const InfoSectionCard(
          title: 'Firebase Crashlytics',
          paragraphs: [
            'We use Firebase Crashlytics (Google LLC) solely to diagnose crashes and improve app stability. Crash reports include stack traces, device model, OS version, app version, and an anonymous installation UUID, and are retained by Google for 90 days.',
          ],
          trailing: InfoLinkTile(
            icon: LucideIcons.shield_check,
            title: 'Firebase Privacy and Security',
            subtitle: 'firebase.google.com/support/privacy',
            url: 'https://firebase.google.com/support/privacy',
          ),
        ),
        const InfoSectionCard(
          title: "Children's Privacy & Rights",
          paragraphs: [
            'Our Service does not knowingly collect personal data from anyone, including children under 13. Because no personal data is collected or stored by us, there is no personal data to access, modify, or delete.',
          ],
        ),
        const InfoLinkTile(
          icon: LucideIcons.mail,
          title: 'Privacy Questions',
          subtitle: 'hey.ravikovind@gmail.com • Karnataka, India',
          url: 'mailto:hey.ravikovind@gmail.com',
        ),
      ],
    );
  }
}
