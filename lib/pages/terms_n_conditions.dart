import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/widgets/info_page_widgets.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class TermsConditionsPage extends StatelessWidget {
  const TermsConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return InfoPageShell(
      title: AppLocalizations.of(context)?.termsOfService ??
          'Terms and Conditions',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Free & Open-Source Educational App (MIT License)',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
        ),
        const InfoSectionCard(
          title: 'Description of Service',
          paragraphs: [
            'Bhagavad Gita: Hindi, EN & AI provides free access to all 18 chapters and 701 verses in Sanskrit, Hindi, and English, along with commentaries, bookmarks, search, native voice/audio, and optional on-device Gita AI (RAG).',
          ],
        ),
        const InfoSectionCard(
          title: 'AI-Generated Content Disclaimer',
          bullets: [
            'Gita AI responses are generated locally for educational and reflective purposes only.',
            'On-device models may occasionally paraphrase or make mistakes. Always verify teachings against the cited verses in the app.',
            'AI responses do not constitute professional, medical, legal, or formal religious counsel.',
            'Optional downloaded models are subject to their respective open-source model licenses.',
          ],
        ),
        const InfoSectionCard(
          title: 'Open Source & Attribution',
          paragraphs: [
            'The Bhagavad Gita scripture is in the public domain. This application is released under the MIT License, with verse data attributed to Pt. Prashant Tripathi\'s Bhagavad Gita API.',
          ],
          trailing: InfoLinkTile(
            icon: LucideIcons.code,
            title: 'Source Code on GitHub',
            subtitle: 'github.com/ravikovind/gita',
            url: 'https://github.com/ravikovind/gita',
          ),
        ),
        const InfoSectionCard(
          title: 'User Responsibilities & Liability',
          bullets: [
            'Use the Service for lawful, educational, and respectful purposes only.',
            'Provided "as is" without warranties; the developers are not liable for indirect or incidental damages.',
            'No ads, no subscriptions, and no religious organization affiliation.',
            'Governed by the laws of India (Karnataka).',
          ],
        ),
        const InfoLinkTile(
          icon: LucideIcons.mail,
          title: 'Questions about Terms',
          subtitle: 'hey.ravikovind@gmail.com',
          url: 'mailto:hey.ravikovind@gmail.com',
        ),
      ],
    );
  }
}
