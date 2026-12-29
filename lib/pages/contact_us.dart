import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/widgets/info_page_widgets.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InfoPageShell(
      title: AppLocalizations.of(context)?.contactUs ?? 'Contact Us',
      children: [
        const InfoSectionCard(
          title: 'Get in Touch',
          paragraphs: [
            "We'd love to hear your feedback, bug reports, translation improvements, or suggestions. We usually respond within 24–48 hours.",
          ],
        ),
        const InfoLinkTile(
          icon: LucideIcons.mail,
          title: 'General Inquiries & Feedback',
          subtitle: 'hey.ravikovind@gmail.com',
          url: 'mailto:hey.ravikovind@gmail.com?subject=Bhagavad%20Gita%20App',
        ),
        const InfoLinkTile(
          icon: LucideIcons.bug,
          title: 'Report a Bug',
          subtitle: 'Include device model, OS, and app version',
          url:
              'mailto:hey.ravikovind@gmail.com?subject=Problem%20Report:%20Bhagavad%20Gita%20Application',
        ),
        const InfoLinkTile(
          icon: LucideIcons.code,
          title: 'Contribute on GitHub',
          subtitle: 'github.com/ravikovind/gita (MIT License)',
          url: 'https://github.com/ravikovind/gita',
        ),
        const InfoLinkTile(
          icon: LucideIcons.globe,
          title: 'Developer Website',
          subtitle: 'ravikovind.github.io',
          url: 'https://ravikovind.github.io',
        ),
        const InfoLinkTile(
          icon: LucideIcons.star,
          title: 'Rate on Google Play',
          subtitle: 'play.google.com/store/apps/details?id=com.gita',
          url: 'https://play.google.com/store/apps/details?id=com.gita',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            'Based in Karnataka, India 🇮🇳 • Crafted with ❤️',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
