import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/route/routes.dart';
import 'package:gita/core/utils/contants.dart';
import 'package:gita/core/utils/extenstions.dart';
import 'package:gita/core/utils/theme.dart';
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
            const _LocalAiSettingsTile(),
            const _SemanticEmbedderTile(),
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

class _LocalAiSettingsTile extends StatefulWidget {
  const _LocalAiSettingsTile();

  @override
  State<_LocalAiSettingsTile> createState() => _LocalAiSettingsTileState();
}

class _LocalAiSettingsTileState extends State<_LocalAiSettingsTile> {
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
        if (kIsWeb) {
          return const SizedBox.shrink();
        }

        final isDownloading = ragState.isDownloadingModel;
        final downloadingId = ragState.downloadingModelId;
        final progress = ragState.downloadProgress;
        final error = ragState.downloadError;
        final usingLlm = ragState.useLocalLlm &&
            ragState.engineName != 'Retrieval Mode';

        return ExpansionTile(
          title: Text(l10n?.localAiTitle ?? 'Local AI (Small LLM)'),
          subtitle: Text(
            isDownloading
                ? 'Downloading... $progress%'
                : usingLlm
                    ? 'Active: ${ragState.engineName}'
                    : (l10n?.localAiSubtitleEmpty ??
                        'Optional offline AI models'),
          ),
          childrenPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    LucideIcons.info,
                    size: 14,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n?.localAiDisclaimer ??
                          'On-device AI responses may vary in accuracy and speed. Always verify with the cited shlokas.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ),
                ],
              ),
            ),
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

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 0,
                color: isActive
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
                              preset.displayName,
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
                              '${preset.approximateSize} • ${preset.recommendedRam}',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        preset.description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      if (isThisDownloading) ...[
                        LinearProgressIndicator(value: progress / 100.0),
                        const SizedBox(height: 4),
                        Text(
                          'Downloading in background... $progress%',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ] else if (!isInstalled) ...[
                        SizedBox(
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
                        ),
                      ] else ...[
                        Row(
                          children: [
                            Expanded(
                              child: isActive
                                  ? FilledButton.icon(
                                      onPressed: ragState.isLoadingModel
                                          ? null
                                          : () => context.read<RagBloc>().add(
                                                SetLlmEngine(
                                                  const RetrievalOnlyEngine(),
                                                  useLocalLlm: false,
                                                  modelId: preset.id,
                                                ),
                                              ),
                                      icon: ragState.isLoadingModel
                                          ? const SizedBox(
                                              width: 14,
                                              height: 14,
                                              child:
                                                  CircularProgressIndicator.adaptive(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(
                                              LucideIcons.check,
                                              size: 16,
                                            ),
                                      label: Text(
                                        ragState.isLoadingModel
                                            ? 'Loading model...'
                                            : 'Active (Tap to Unload)',
                                      ),
                                    )
                                  : FilledButton.icon(
                                      onPressed: ragState.isLoadingModel
                                          ? null
                                          : () => context.read<RagBloc>().add(
                                                SetLlmEngine(
                                                  EdgeAiLlmEngine(
                                                    modelLabel:
                                                        preset.displayName,
                                                  ),
                                                  useLocalLlm: true,
                                                  modelId: preset.id,
                                                ),
                                              ),
                                      icon: const Icon(
                                        LucideIcons.play,
                                        size: 16,
                                      ),
                                      label: const Text('Load Model'),
                                    ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'Delete ${preset.approximateSize}',
                              onPressed: () async {
                                final ragBloc = context.read<RagBloc>();
                                if (isActive) {
                                  ragBloc.add(
                                    SetLlmEngine(
                                      const RetrievalOnlyEngine(),
                                      useLocalLlm: false,
                                      modelId: preset.id,
                                    ),
                                  );
                                }
                                await _manager.uninstall(preset);
                                await _refreshAllInstalled();
                              },
                              icon: Icon(
                                LucideIcons.trash,
                                size: 18,
                                color: colors.error,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
            if (error != null) ...[
              const SizedBox(height: 6),
              Text(
                error,
                style: TextStyle(color: colors.error),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SemanticEmbedderTile extends StatefulWidget {
  const _SemanticEmbedderTile();

  @override
  State<_SemanticEmbedderTile> createState() => _SemanticEmbedderTileState();
}

class _SemanticEmbedderTileState extends State<_SemanticEmbedderTile> {
  final EdgeAiModelManager _manager = const EdgeAiModelManager();
  final Map<String, bool> _installedMap = <String, bool>{};
  String? _downloadingId;
  int _progress = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _refreshInstalled();
    }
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
    if (kIsWeb) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final hasAnyInstalled = _installedMap.values.any((v) => v);

    return ExpansionTile(
      title: const Text('Smart Semantic Search (EmbeddingGemma)'),
      subtitle: Text(
        _downloadingId != null
            ? 'Downloading... $_progress%'
            : hasAnyInstalled
                ? 'Installed • Hybrid BM25 + Vector Search'
                : 'Optional ungated GGUF embedder (no token needed)',
      ),
      childrenPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      children: [
        ...EdgeAiEmbedderPreset.presets.map((preset) {
          final isInstalled = _installedMap[preset.id] ?? false;
          final isThisDownloading = _downloadingId == preset.id;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            elevation: 0,
            color: isInstalled
                ? colors.primaryContainer.withValues(alpha: 0.4)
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
                          preset.displayName,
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
                          '${preset.approximateSize} • ${preset.dimensions}d',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    preset.description,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  if (isThisDownloading) ...[
                    LinearProgressIndicator(value: _progress / 100.0),
                    const SizedBox(height: 4),
                    Text(
                      'Downloading... $_progress%',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ] else if (!isInstalled) ...[
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonalIcon(
                        onPressed: _downloadingId != null
                            ? null
                            : () => _download(preset),
                        icon: const Icon(LucideIcons.download, size: 16),
                        label: Text('Download ${preset.approximateSize}'),
                      ),
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.check,
                                size: 16,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Installed',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(color: colors.primary),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete ${preset.approximateSize}',
                          onPressed: () async {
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
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
        if (_error != null) ...[
          const SizedBox(height: 6),
          Text(
            _error!,
            style: TextStyle(color: colors.error),
          ),
        ],
      ],
    );
  }
}

