import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/route/routes.dart';
import 'package:gita/core/utils/contants.dart';
import 'package:gita/core/utils/extenstions.dart';
import 'package:gita/core/utils/theme.dart';
import 'package:gita/core/widgets/info_page_widgets.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:gita/localization/localization_bloc.dart';
import 'package:gita/rag/bloc/rag_bloc.dart';
import 'package:gita/rag/services/edge_ai_llm_engine.dart';
import 'package:gita/rag/services/edge_ai_model_manager.dart';
import 'package:gita/rag/services/llm_engine.dart';
import 'package:gita/theme/theme_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.settings ?? "Settings",
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (kIsWeb)
              ExpansionTile(
                title: const Text(
                  "Mobile Versions",
                ),
                subtitle: Text(
                  "Download the app on your mobile device to get the best experience.",
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.4,
                        wordSpacing: 2.4,
                      ),
                ),
                children: [
                  ListTile(
                    title: const Text(
                      "Android, Tab & Android TV",
                    ),
                    subtitle: Text(
                      "Download & Install from Google Play Store",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.4,
                            wordSpacing: 2.4,
                          ),
                    ),
                    trailing: const Icon(LucideIcons.share),
                    onTap: () async {
                      final uri = Uri.parse('https://$kAndroidURL');
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),
                  ListTile(
                    title: const Text(
                      "Linux (Snap)",
                    ),
                    subtitle: Text(
                      "Install from Snap Store",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.4,
                            wordSpacing: 2.4,
                          ),
                    ),
                    trailing: const Icon(LucideIcons.share),
                    onTap: () async {
                      final uri = Uri.parse('https://snapcraft.io/gita');
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),
                  ListTile(
                    title: const Text(
                      "Windows",
                    ),
                    subtitle: Text(
                      "Download from GitHub Releases",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.4,
                            wordSpacing: 2.4,
                          ),
                    ),
                    trailing: const Icon(LucideIcons.share),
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
                  ListTile(
                    title: const Text(
                      "macOS (14.0+)",
                    ),
                    subtitle: Text(
                      "Download from GitHub Releases (unsigned)",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.4,
                            wordSpacing: 2.4,
                          ),
                    ),
                    trailing: const Icon(LucideIcons.share),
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
                  ListTile(
                    title: const Text(
                      "iOS & iPadOS",
                    ),
                    subtitle: Text(
                      "Coming Soon",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .error
                                .withValues(alpha: 0.8),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.4,
                            wordSpacing: 2.4,
                          ),
                    ),
                    trailing: const Icon(LucideIcons.share),
                  ),
                ],
              )
            else
              ListTile(
                title: Text(
                  AppLocalizations.of(context)?.webVersion ?? "Web Version",
                ),
                subtitle: Text(
                  "shrimadbhagavadgita.web.app",
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.4,
                        wordSpacing: 2.4,
                      ),
                ),
                trailing: const Icon(LucideIcons.share),
                onTap: () async {
                  final uri = Uri.parse('https://shrimadbhagavadgita.web.app/');
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
              ),
            ExpansionTile(
              title: Text(
                AppLocalizations.of(context)?.theme ?? 'Theme',
              ),
              childrenPadding: EdgeInsets.zero,
              children: [
                RadioGroup<ThemeMode>(
                  groupValue: context.read<ThemeBloc>().state.$1,
                  onChanged: (value) {
                    if (value == null) return;
                    context.read<ThemeBloc>().add(SetTheme(mode: value));
                  },
                  child: Column(
                    children: ThemeMode.values
                        .map(
                          (mode) => RadioListTile<ThemeMode>(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              mode.name == 'system'
                                  ? AppLocalizations.of(context)?.themeSystem ??
                                      'System'
                                  : mode.name == 'light'
                                      ? AppLocalizations.of(context)
                                              ?.themeLight ??
                                          'Light'
                                      : mode.name == 'dark'
                                          ? AppLocalizations.of(context)
                                                  ?.themeDark ??
                                              'Dark'
                                          : mode.name.capitalize,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            value: mode,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
            ExpansionTile(
              title: Text(
                AppLocalizations.of(context)?.fontSize ?? 'Font Size',
              ),
              childrenPadding: EdgeInsets.zero,
              children: [
                RadioGroup<TextSizeMode>(
                  groupValue: context.read<ThemeBloc>().state.$2,
                  onChanged: (value) {
                    if (value == null) return;
                    context.read<ThemeBloc>().add(SetFontSize(mode: value));
                  },
                  child: Column(
                    children: TextSizeMode.values
                        .map(
                          (mode) => RadioListTile<TextSizeMode>(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              mode.name == 'small'
                                  ? AppLocalizations.of(context)
                                          ?.fontSizeSmall ??
                                      'Small'
                                  : mode.name == 'normal'
                                      ? AppLocalizations.of(context)
                                              ?.fontSizeNormal ??
                                          'Normal'
                                      : mode.name == 'large'
                                          ? AppLocalizations.of(context)
                                                  ?.fontSizeLarge ??
                                              'Large'
                                          : mode.name == 'xl'
                                              ? AppLocalizations.of(context)
                                                      ?.fontSizeXl ??
                                                  'Extra Large'
                                              : mode.name.capitalize,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            value: mode,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
            ExpansionTile(
              title: Text(
                AppLocalizations.of(context)?.language ?? 'Language',
              ),
              childrenPadding: EdgeInsets.zero,
              children: [
                RadioGroup<Locale>(
                  groupValue: Localizations.localeOf(context),
                  onChanged: (value) {
                    if (value == null) return;
                    BlocProvider.of<LocalizationBloc>(context).add(
                      ChangeLanguage(locale: value),
                    );
                  },
                  child: Column(
                    children: AppLocalizations.supportedLocales
                        .map(
                          (locale) => RadioListTile<Locale>(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              locale.languageCodeInEnglish,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            value: locale,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
            const _LocalAiAndSearchTile(),
            const GitaFaqsExpansionTile(),
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.about ?? "About",
              ),
              trailing: const Icon(LucideIcons.book_type),
              onTap: () => context.pushNamed(kAboutUsRoute),
            ),
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.privacyPolicy ?? "Privacy Policy",
              ),
              trailing: const Icon(LucideIcons.globe_lock),
              onTap: () => context.pushNamed(kPrivacyPolicyRoute),
            ),
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.termsOfService ??
                    "Terms of Service",
              ),
              trailing: const Icon(LucideIcons.book_copy),
              onTap: () => context.pushNamed(kTermsAndConditionsRoute),
            ),
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.contactUs ?? "Contact us",
              ),
              trailing: const Icon(LucideIcons.contact),
              onTap: () => context.pushNamed(kContactUsRoute),
            ),
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.license ?? "License",
              ),
              trailing: const Icon(LucideIcons.book),
              onTap: () async {
                final info = await PackageInfo.fromPlatform();
                if (!context.mounted) return;
                showLicensePage(
                  context: context,
                  applicationName:
                      'Bhagavad Gita(श्रीमद् भगवद् गीता [Gita - The Song of The Lord])',
                  applicationVersion: 'v${info.version}+${info.buildNumber}',
                  applicationIcon: const SizedBox(
                    height: 100.0,
                    width: 100.0,
                    child: Image(
                      image: AssetImage('gita/logo.png'),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(
              height: 64.0,
            ),
            Text(
              "Crafted with ❤️ in India 🇮🇳",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
            ),
            Text(
              AppLocalizations.of(context)?.app ?? 'श्रीमद् भगवद् गीता',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
            ),
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) {
                final info = snapshot.data;
                if (info == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 4.0, bottom: 4.0),
                  child: Text(
                    'v${info.version}+${info.buildNumber}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                );
              },
            ),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                text: '© ${DateTime.now().year} ',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      fontWeight: FontWeight.bold,
                    ),
                children: [
                  TextSpan(
                    text: 'Ravi Kovind',
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        final uri = Uri.parse(
                          'https://ravikovind.github.io/',
                        );
                        launchUrl(uri, mode: LaunchMode.externalApplication);
                      },
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.bold,
                        ),
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Icon(
                          LucideIcons.share,
                          size: 16,
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                  const TextSpan(text: '  •  '),
                  TextSpan(
                    text: 'GitHub',
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        final uri = Uri.parse(
                          'https://github.com/ravikovind/gita',
                        );
                        launchUrl(uri, mode: LaunchMode.externalApplication);
                      },
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Icon(
                          LucideIcons.external_link,
                          size: 14,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 64,
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalAiAndSearchTile extends StatefulWidget {
  const _LocalAiAndSearchTile();

  @override
  State<_LocalAiAndSearchTile> createState() => _LocalAiAndSearchTileState();
}

class _LocalAiAndSearchTileState extends State<_LocalAiAndSearchTile> {
  final EdgeAiModelManager _manager = const EdgeAiModelManager();
  String? _activeEmbedderName;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _refreshEmbedderName();
    }
  }

  Future<void> _refreshEmbedderName() async {
    String? found;
    for (final preset in EdgeAiEmbedderPreset.presets) {
      try {
        if (await _manager.isEmbedderInstalled(preset)) {
          found = preset.displayName;
          break;
        }
      } catch (_) {}
    }
    if (mounted && found != _activeEmbedderName) {
      setState(() => _activeEmbedderName = found);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    return BlocBuilder<RagBloc, RagState>(
      buildWhen: (prev, curr) =>
          prev.isDownloadingModel != curr.isDownloadingModel ||
          prev.downloadProgress != curr.downloadProgress ||
          prev.useLocalLlm != curr.useLocalLlm ||
          prev.engineName != curr.engineName,
      builder: (context, ragState) {
        final usingLlm =
            ragState.useLocalLlm && ragState.engineName != 'Retrieval Mode';
        final embedder = _activeEmbedderName;

        final String subtitle;
        if (ragState.isDownloadingModel) {
          subtitle = 'Downloading... ${ragState.downloadProgress}%';
        } else if (usingLlm && embedder != null) {
          subtitle = 'Active: ${ragState.engineName} | $embedder';
        } else if (usingLlm) {
          subtitle = 'Active: ${ragState.engineName}';
        } else if (embedder != null) {
          subtitle = 'Active: Retrieval Mode | $embedder';
        } else {
          subtitle = l10n?.localAiSubtitleEmpty ??
              'Smart Search & optional offline AI models';
        }

        return ExpansionTile(
          title: Text(l10n?.localAiTitle ?? 'Smart Search & Local AI'),
          subtitle: Text(subtitle),
          childrenPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          children: [
            _SemanticSearchSection(onChanged: _refreshEmbedderName),
            const Divider(height: 24),
            const _LocalLlmSection(),
          ],
        );
      },
    );
  }
}

Future<bool> _confirmRemoveModel(
  BuildContext context,
  String modelName,
  String size,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Remove model?'),
      content: Text(
        'Are you sure you want to remove "$modelName" ($size)? You can download it again anytime.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
            foregroundColor: Theme.of(dialogContext).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Remove'),
        ),
      ],
    ),
  );
  return result ?? false;
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _SectionNote extends StatelessWidget {
  const _SectionNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 2, bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(
            color: colors.primary.withValues(alpha: 0.65),
            width: 3,
          ),
        ),
      ),
      child: Text(
        text.replaceAll('. ', '.\n').trim(),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
      ),
    );
  }
}

class _PresetCard extends StatelessWidget {
  const _PresetCard({
    required this.title,
    required this.badge,
    required this.description,
    required this.isHighlighted,
    required this.action,
  });

  final String title;
  final String badge;
  final String description;
  final bool isHighlighted;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      color: isHighlighted
          ? colors.primaryContainer.withValues(alpha: 0.45)
          : colors.surfaceContainerHighest.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badge,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            action,
          ],
        ),
      ),
    );
  }
}

class _SemanticSearchSection extends StatefulWidget {
  const _SemanticSearchSection({this.onChanged});

  final VoidCallback? onChanged;

  @override
  State<_SemanticSearchSection> createState() => _SemanticSearchSectionState();
}

class _SemanticSearchSectionState extends State<_SemanticSearchSection> {
  final EdgeAiModelManager _manager = const EdgeAiModelManager();
  final Map<String, bool> _installedMap = <String, bool>{};
  String? _downloadingId;
  int _progress = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refreshInstalled();
  }

  Future<void> _refreshInstalled() async {
    final next = <String, bool>{};
    for (final preset in EdgeAiEmbedderPreset.presets) {
      try {
        next[preset.id] = await _manager.isEmbedderInstalled(preset);
      } catch (_) {
        next[preset.id] = false;
      }
    }
    if (!mounted) return;
    setState(() {
      _installedMap
        ..clear()
        ..addAll(next);
    });
    widget.onChanged?.call();
  }

  Future<void> _download(EdgeAiEmbedderPreset preset) async {
    if (_downloadingId != null) return;
    setState(() {
      _downloadingId = preset.id;
      _progress = 0;
      _error = null;
    });
    try {
      await _manager.installEmbedder(
        preset,
        onProgress: (pct) {
          if (mounted) setState(() => _progress = pct);
        },
      );
      await _refreshInstalled();
    } catch (e) {
      if (mounted) setState(() => _error = 'Download failed: $e');
    } finally {
      if (mounted) setState(() => _downloadingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
          title: '1. Smart Semantic Search (EmbeddingGemma)',
        ),
        ...EdgeAiEmbedderPreset.presets.map((preset) {
          final isInstalled = _installedMap[preset.id] ?? false;
          final isThisDownloading = _downloadingId == preset.id;

          final Widget action;
          if (isThisDownloading) {
            action = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(value: _progress / 100.0),
                const SizedBox(height: 4),
                Text(
                  'Downloading in background... $_progress%',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            );
          } else if (!isInstalled) {
            action = SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed:
                    _downloadingId != null ? null : () => _download(preset),
                icon: const Icon(LucideIcons.download, size: 16),
                label: Text('Download ${preset.approximateSize}'),
              ),
            );
          } else {
            action = Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: null,
                    icon: const Icon(LucideIcons.check, size: 16),
                    label: const Text('Installed | Active'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Delete ${preset.approximateSize}',
                  onPressed: () async {
                    final confirmed = await _confirmRemoveModel(
                      context,
                      preset.displayName,
                      preset.approximateSize,
                    );
                    if (!confirmed) return;
                    await _manager.uninstallEmbedder(preset);
                    await _refreshInstalled();
                  },
                  icon: Icon(
                    LucideIcons.trash,
                    size: 18,
                    color: colors.error,
                  ),
                ),
              ],
            );
          }

          return _PresetCard(
            title: preset.displayName,
            badge: '${preset.approximateSize} • ${preset.dimensions}d',
            description: preset.description,
            isHighlighted: isInstalled,
            action: action,
          );
        }),
        if (_error != null) ...[
          const SizedBox(height: 6),
          Text(
            _error!,
            style: TextStyle(color: colors.error),
          ),
        ],
        const _SectionNote(
          text:
              'Why: Finds shlokas by meaning even when your exact words are not in the verse. Everything runs 100% on-device only — private & offline.',
        ),
      ],
    );
  }
}

class _LocalLlmSection extends StatefulWidget {
  const _LocalLlmSection();

  @override
  State<_LocalLlmSection> createState() => _LocalLlmSectionState();
}

class _LocalLlmSectionState extends State<_LocalLlmSection> {
  final EdgeAiModelManager _manager = const EdgeAiModelManager();
  final Map<String, bool> _installedMap = <String, bool>{};

  @override
  void initState() {
    super.initState();
    _refreshAllInstalled();
  }

  Future<void> _refreshAllInstalled() async {
    final next = <String, bool>{};
    for (final preset in EdgeAiModelPreset.presets) {
      try {
        next[preset.id] = await _manager.isInstalled(preset);
      } catch (_) {
        next[preset.id] = false;
      }
    }
    if (mounted) {
      setState(() {
        _installedMap
          ..clear()
          ..addAll(next);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return BlocConsumer<RagBloc, RagState>(
      listenWhen: (prev, curr) =>
          prev.isDownloadingModel && !curr.isDownloadingModel,
      listener: (context, state) => _refreshAllInstalled(),
      builder: (context, ragState) {
        final isDownloading = ragState.isDownloadingModel;
        final downloadingId = ragState.downloadingModelId;
        final progress = ragState.downloadProgress;
        final error = ragState.downloadError;
        final usingLlm =
            ragState.useLocalLlm && ragState.engineName != 'Retrieval Mode';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeader(title: '2. Local AI (Small LLM)'),
            if (usingLlm)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => context.read<RagBloc>().add(
                          const SetLlmEngine(
                            RetrievalOnlyEngine(),
                            useLocalLlm: false,
                          ),
                        ),
                    icon: const Icon(LucideIcons.zap, size: 16),
                    label: const Text('Switch to Instant Retrieval Mode (1ms)'),
                  ),
                ),
              ),
            ...EdgeAiModelPreset.presets.map((preset) {
              final isInstalled = _installedMap[preset.id] ?? false;
              final isThisDownloading =
                  isDownloading && downloadingId == preset.id;
              final isActive =
                  usingLlm && ragState.selectedModelId == preset.id;

              final Widget action;
              if (isThisDownloading) {
                action = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(value: progress / 100.0),
                    const SizedBox(height: 4),
                    Text(
                      'Downloading in background... $progress%',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                );
              } else if (!isInstalled) {
                action = SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: isDownloading
                        ? null
                        : () => context
                            .read<RagBloc>()
                            .add(DownloadLocalModel(preset)),
                    icon: const Icon(LucideIcons.download, size: 16),
                    label: Text(
                      '${l10n?.localAiDownload ?? 'Download'} ${preset.approximateSize}',
                    ),
                  ),
                );
              } else {
                action = Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: null,
                        icon: const Icon(LucideIcons.check, size: 16),
                        label: Text(
                          isActive
                              ? 'Installed | Active'
                              : 'Installed',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Delete ${preset.approximateSize}',
                      onPressed: () async {
                        final ragBloc = context.read<RagBloc>();
                        final confirmed = await _confirmRemoveModel(
                          context,
                          preset.displayName,
                          preset.approximateSize,
                        );
                        if (!confirmed) return;
                        await _manager.uninstall(preset);
                        await _refreshAllInstalled();
                        if (isActive) {
                          final nextBest = await _manager.bestInstalledModel();
                          if (nextBest != null) {
                            ragBloc.add(
                              SetLlmEngine(
                                EdgeAiLlmEngine(
                                  modelLabel: nextBest.displayName,
                                ),
                                useLocalLlm: true,
                                modelId: nextBest.id,
                              ),
                            );
                          } else {
                            ragBloc.add(
                              SetLlmEngine(
                                const RetrievalOnlyEngine(),
                                useLocalLlm: false,
                                modelId: preset.id,
                              ),
                            );
                          }
                        }
                      },
                      icon: Icon(
                        LucideIcons.trash,
                        size: 18,
                        color: colors.error,
                      ),
                    ),
                  ],
                );
              }

              return _PresetCard(
                title: preset.displayName,
                badge: '${preset.approximateSize} • ${preset.recommendedRam}',
                description: preset.description,
                isHighlighted: isActive,
                action: action,
              );
            }),
            if (error != null) ...[
              const SizedBox(height: 6),
              Text(
                error,
                style: TextStyle(color: colors.error),
              ),
            ],
            _SectionNote(
              text:
                  'Why: Summarizes retrieved shlokas into natural conversational answers. Everything runs 100% on-device only — private & offline. ${l10n?.localAiDisclaimer ?? 'On-device AI responses may vary in accuracy and speed. Always verify with the cited shlokas.'}',
            ),
          ],
        );
      },
    );
  }
}

