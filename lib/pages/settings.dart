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
import 'package:gita/rag/services/voice_input_service.dart';
import 'package:gita/rag/services/voice_output_service.dart';
import 'package:gita/theme/theme_bloc.dart';
import 'package:go_router/go_router.dart';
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
                      "Android, Tab, Android TV & Wear OS(Watch)",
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
                      final uri = Uri.parse(
                        'https://play.app.goo.gl/?link=https://$kAndroidURL',
                      );
                      await launchUrl(uri);
                    },
                  ),
                  ListTile(
                    title: const Text(
                      "Windows",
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
                  ListTile(
                    title: const Text(
                      "iOS, MacOS & iPadOS",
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
                  final uri = Uri(
                    path: 'shrimadbhagavadgita.web.app',
                    scheme: 'https',
                  );
                  await launchUrl(uri);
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
              onTap: () async => showLicensePage(
                context: context,
                applicationName:
                    'Bhagavad Gita(श्रीमद् भगवद् गीता [Gita - The Song of The Lord])',
                applicationVersion: '3.0.0',
                applicationIcon: const SizedBox(
                  height: 100.0,
                  width: 100.0,
                  child: Image(
                    image: AssetImage('gita/logo.png'),
                  ),
                ),
              ),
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

                        try {
                          launchUrl(uri);
                        } catch (e) {
                          throw 'There was an error trying to launch the URL: $uri';
                        }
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    LucideIcons.info,
                    size: 14,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n?.localAiDisclaimer ??
                          'On-device AI responses may vary in accuracy and speed. Always verify with the cited shlokas.',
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
                              borderRadius: BorderRadius.circular(12),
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
                                      onPressed: () =>
                                          context.read<RagBloc>().add(
                                                SetLlmEngine(
                                                  const RetrievalOnlyEngine(),
                                                  useLocalLlm: false,
                                                  modelId: preset.id,
                                                ),
                                              ),
                                      icon: const Icon(
                                        LucideIcons.check,
                                        size: 16,
                                      ),
                                      label: const Text('Active (Tap to Unload)'),
                                    )
                                  : FilledButton.icon(
                                      onPressed: () =>
                                          context.read<RagBloc>().add(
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
            const Divider(height: 20),
            const _VoiceSettingsCard(),
          ],
        );
      },
    );
  }
}

class _VoiceSettingsCard extends StatefulWidget {
  const _VoiceSettingsCard();

  @override
  State<_VoiceSettingsCard> createState() => _VoiceSettingsCardState();
}

class _VoiceSettingsCardState extends State<_VoiceSettingsCard> {
  final VoiceInputService _stt = VoiceInputService();
  final VoiceOutputService _tts = VoiceOutputService();
  bool? _hasMicPermission;
  List<Map<String, String>> _voices = const <Map<String, String>>[];

  @override
  void initState() {
    super.initState();
    _loadVoiceState();
  }

  @override
  void dispose() {
    _stt.dispose();
    _tts.dispose();
    super.dispose();
  }

  Future<void> _loadVoiceState() async {
    final perm = await _stt.ensureMicPermission();
    final voices = await _tts.getVoices();
    if (mounted) {
      setState(() {
        _hasMicPermission = perm;
        _voices = voices;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final ragState = context.watch<RagBloc>().state;
    final selectedVoiceName = ragState.selectedTtsVoice?['name'];

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.mic, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n?.voiceSettingsTitle ?? 'Voice & Speech Settings',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                if (_hasMicPermission == false)
                  TextButton(
                    onPressed: () async {
                      final ok = await _stt.ensureMicPermission();
                      if (mounted) setState(() => _hasMicPermission = ok);
                    },
                    child: Text(l10n?.voiceGrantMic ?? 'Grant Mic'),
                  )
                else if (_hasMicPermission == true)
                  Text(
                    l10n?.voiceMicReady ?? 'Mic Ready',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                        ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (_voices.isNotEmpty)
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      initialValue: _voices.any(
                        (v) => v['name'] == selectedVoiceName,
                      )
                          ? selectedVoiceName
                          : null,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText:
                            l10n?.voiceOutputLabel ?? 'Voice Output (TTS)',
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(
                            l10n?.voiceSystemDefault ?? 'System Default',
                          ),
                        ),
                        ..._voices.map(
                          (v) => DropdownMenuItem<String?>(
                            value: v['name'],
                            child: Text(
                              '${v['name']} (${v['locale']})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (name) {
                        if (name == null) {
                          context.read<RagBloc>().add(
                                const SetVoiceSettings(clearTtsVoice: true),
                              );
                        } else {
                          final voice = _voices.firstWhere(
                            (v) => v['name'] == name,
                          );
                          context.read<RagBloc>().add(
                                SetVoiceSettings(ttsVoice: voice),
                              );
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: l10n?.voiceTest ?? 'Test voice',
                    onPressed: () => _tts.toggleSpeak(
                      'Namaste. Ask anything from the Bhagavad Gita.',
                      preferredVoice: ragState.selectedTtsVoice,
                    ),
                    icon: const Icon(LucideIcons.volume_2, size: 18),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
