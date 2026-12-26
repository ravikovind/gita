import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/route/routes.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class DownloadPage extends StatelessWidget {
  const DownloadPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar.large(
            expandedHeight: 200.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Download',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              centerTitle: false,
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Theme.of(context).colorScheme.primaryContainer,
                      Theme.of(context).colorScheme.surface,
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(
                    LucideIcons.download,
                    size: 80,
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.3),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero Section
                  Card(
                    elevation: 0,
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer
                        .withValues(alpha: 0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          Text(
                            'ॐ',
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'श्रीमद् भगवद् गीता',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Bhagavad Gita: Hindi, EN & AI',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Experience the divine wisdom on all your devices',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Available Now Section
                  Text(
                    'Available Now',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2.0,
                        ),
                  ),
                  const SizedBox(height: 16),

                  // Android Download Card
                  _PlatformCard(
                    icon: LucideIcons.smartphone,
                    title: 'Android',
                    subtitle: 'Phones & Tablets',
                    description:
                        'Get the full experience on your Android devices',
                    buttonText: 'Download from Play Store',
                    buttonIcon: LucideIcons.play,
                    live: true,
                    onTap: () async {
                      final uri = Uri.parse(
                        'https://play.google.com/store/apps/details?id=com.gita',
                      );
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // Web Card
                  _PlatformCard(
                    icon: LucideIcons.globe,
                    title: 'Web',
                    subtitle: 'Access from any browser',
                    description:
                        'No installation required, works on all devices',
                    buttonText: 'Open Web App',
                    buttonIcon: LucideIcons.external_link,
                    live: true,
                    onTap: () async {
                      final uri = Uri.parse(
                        'https://shrimadbhagavadgita.web.app/',
                      );
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    },
                  ),

                  const SizedBox(height: 16),

                  // Linux Snap Card
                  _PlatformCard(
                    icon: LucideIcons.terminal,
                    title: 'Linux',
                    subtitle: 'Snap Store (Ubuntu, Pop!_OS & more)',
                    description:
                        'Native desktop app with offline Gita AI (llama.cpp & LiteRT-LM)',
                    buttonText: 'Get on Snap Store',
                    buttonIcon: LucideIcons.download,
                    live: true,
                    onTap: () async {
                      final uri = Uri.parse('https://snapcraft.io/gita');
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // macOS Card
                  _PlatformCard(
                    icon: LucideIcons.laptop,
                    title: 'macOS',
                    subtitle: 'macOS 14.0+ (GitHub Release)',
                    description:
                        'Native Mac build with offline Gita AI (unsigned; Right-click → Open)',
                    buttonText: 'Download from GitHub',
                    buttonIcon: LucideIcons.download,
                    live: true,
                    onTap: () async {
                      final uri = Uri.parse(
                        'https://github.com/ravikovind/gita/releases/latest/download/gita-macos.zip',
                      );
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // Windows Card
                  _PlatformCard(
                    icon: LucideIcons.monitor,
                    title: 'Windows',
                    subtitle: 'Windows x64 (GitHub Release)',
                    description:
                        'Native Windows build with offline Gita AI',
                    buttonText: 'Download from GitHub',
                    buttonIcon: LucideIcons.download,
                    live: true,
                    onTap: () async {
                      final uri = Uri.parse(
                        'https://github.com/ravikovind/gita/releases/latest/download/gita-windows-x64.zip',
                      );
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // Coming Soon Section
                  Text(
                    'COMING SOON',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .tertiary
                              .withValues(alpha: 0.7),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2.0,
                        ),
                  ),
                  const SizedBox(height: 16),

                  // iOS Card
                  _PlatformCard(
                    icon: LucideIcons.apple,
                    title: 'iOS & iPadOS',
                    subtitle: 'iPhone & iPad',
                    description: 'Available soon on the App Store',
                    buttonText: 'Notify Me',
                    buttonIcon: LucideIcons.bell,
                    live: false,
                    onTap: () => context.pushNamed(
                      kContactUsRoute,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Features Section
                  Card(
                    elevation: 0,
                    color: Theme.of(context).colorScheme.surfaceContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'App Features',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                          const SizedBox(height: 16),
                          _FeatureItem(
                            icon: LucideIcons.book_open,
                            title: 'Complete Text',
                            subtitle: 'All 18 chapters, 701 verses',
                          ),
                          _FeatureItem(
                            icon: LucideIcons.languages,
                            title: 'Multiple Languages',
                            subtitle: 'Sanskrit, Hindi & English',
                          ),
                          _FeatureItem(
                            icon: LucideIcons.bookmark,
                            title: 'Bookmarks',
                            subtitle: 'Save your favorite verses',
                          ),
                          _FeatureItem(
                            icon: LucideIcons.wifi_off,
                            title: 'Offline Access',
                            subtitle: 'Read anytime, anywhere',
                          ),
                          _FeatureItem(
                            icon: LucideIcons.sparkles,
                            title: 'Free Forever',
                            subtitle: 'No ads, no subscriptions',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlatformCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String description;
  final String buttonText;
  final IconData buttonIcon;
  final bool live;
  final VoidCallback onTap;

  const _PlatformCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.buttonText,
    required this.buttonIcon,
    required this.live,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: live
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)
              : Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: live
                        ? Theme.of(context)
                            .colorScheme
                            .primaryContainer
                            .withValues(alpha: 0.5)
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 32,
                    color: live
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: live
                                  ? Theme.of(context).colorScheme.onSurface
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                if (live)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'LIVE',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onTertiaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: live
                  ? ElevatedButton.icon(
                      onPressed: onTap,
                      icon: Icon(buttonIcon),
                      label: Text(buttonText),
                    )
                  : OutlinedButton.icon(
                      onPressed: onTap,
                      icon: Icon(buttonIcon),
                      label: Text(buttonText),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
