import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/route/routes.dart';
import 'package:gita/core/utils/responsive.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:gita/rag/bloc/rag_bloc.dart';
import 'package:gita/rag/services/edge_ai_llm_engine.dart';
import 'package:gita/rag/services/edge_ai_model_manager.dart';
import 'package:gita/rag/services/llm_engine.dart';
import 'package:gita/rag/services/rag_prompt_builder.dart';
import 'package:gita/rag/services/voice_input_service.dart';
import 'package:gita/rag/services/voice_output_service.dart';
import 'package:gita/widgets/share_card_sheet.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

class AskGitaPage extends StatefulWidget {
  const AskGitaPage({super.key});

  @override
  State<AskGitaPage> createState() => _AskGitaPageState();
}

class _AskGitaPageState extends State<AskGitaPage> with WidgetsBindingObserver {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final VoiceOutputService _voiceOutput = VoiceOutputService();
  final VoiceInputService _voiceInput = VoiceInputService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ensureIndexed();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _voiceInput.dispose();
    _voiceOutput.dispose();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      context.read<RagBloc>().add(const ReleaseModelMemory());
    }
  }

  @override
  void didHaveMemoryPressure() {
    context.read<RagBloc>().add(const ReleaseModelMemory());
  }

  void _ensureIndexed() {
    final gitaState = context.read<GitaBloc>().state;
    final ragBloc = context.read<RagBloc>();
    if (!ragBloc.state.isIndexed && gitaState.chapters.isNotEmpty) {
      ragBloc.add(IndexGita(gitaState.chapters));
    }
  }

  void _submit(String rawText) {
    if (_voiceInput.isListening.value) {
      _voiceInput.stop();
    }
    final text = rawText.trim();
    if (text.isEmpty) return;
    _ensureIndexed();
    final lang = Localizations.localeOf(context).languageCode;
    context.read<RagBloc>().add(AskGita(question: text, languageCode: lang));
    _controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _showEngineSwitcher(
    BuildContext context,
    RagState ragState,
  ) async {
    const manager = EdgeAiModelManager();
    final installed = <EdgeAiModelPreset>[];
    for (final preset in EdgeAiModelPreset.presets) {
      try {
        if (await manager.isInstalled(preset)) installed.add(preset);
      } catch (_) {}
    }
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: BlocBuilder<RagBloc, RagState>(
                builder: (ctx, current) => SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<RagAnswerStyle>(
                    segments: RagAnswerStyle.values
                        .map(
                          (style) => ButtonSegment<RagAnswerStyle>(
                            value: style,
                            label: Text(style.label),
                          ),
                        )
                        .toList(),
                    selected: <RagAnswerStyle>{current.answerStyle},
                    onSelectionChanged: (selection) => ctx
                        .read<RagBloc>()
                        .add(SetAnswerStyle(selection.first)),
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(LucideIcons.zap),
              title: const Text('Retrieval Mode (Instant • 1ms)'),
              trailing:
                  !ragState.useLocalLlm ? const Icon(LucideIcons.check) : null,
              onTap: () {
                context.read<RagBloc>().add(
                      const SetLlmEngine(
                        RetrievalOnlyEngine(),
                        useLocalLlm: false,
                      ),
                    );
                Navigator.pop(sheetCtx);
              },
            ),
            ...installed.map(
              (preset) => ListTile(
                leading: const Icon(LucideIcons.cpu),
                title: Text(preset.displayName),
                subtitle: Text(preset.approximateSize),
                trailing: ragState.useLocalLlm &&
                        ragState.selectedModelId == preset.id
                    ? const Icon(LucideIcons.check)
                    : null,
                onTap: () {
                  context.read<RagBloc>().add(
                        SetLlmEngine(
                          EdgeAiLlmEngine(modelLabel: preset.displayName),
                          useLocalLlm: true,
                          modelId: preset.id,
                        ),
                      );
                  Navigator.pop(sheetCtx);
                },
              ),
            ),
            ListTile(
              leading: const Icon(LucideIcons.settings),
              title: Text(
                AppLocalizations.of(context)?.askGitaManageModels ??
                    'Manage & Download Models',
              ),
              onTap: () {
                Navigator.pop(sheetCtx);
                context.pushNamed(kSettingsRoute);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAiGuideSheet(BuildContext context, RagState ragState) async {
    const manager = EdgeAiModelManager();
    final installedLlms = <String>{};
    final installedEmbedders = <String>{};
    for (final p in EdgeAiModelPreset.presets) {
      if (await manager.isInstalled(p)) installedLlms.add(p.id);
    }
    for (final p in EdgeAiEmbedderPreset.presets) {
      if (await manager.isEmbedderInstalled(p)) installedEmbedders.add(p.id);
    }
    if (!context.mounted) return;

    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final usingLlm =
        ragState.useLocalLlm && ragState.engineName != 'Retrieval Mode';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                Icon(LucideIcons.sparkles, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'How Gita AI & Search Works',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(sheetCtx),
                  icon: const Icon(LucideIcons.x),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              color: colors.primaryContainer.withValues(alpha: 0.35),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Current Setup',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(sheetCtx);
                            _showEngineSwitcher(context, ragState);
                          },
                          child: const Text('Switch Mode'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Answer Mode: ${usingLlm ? ragState.engineName : 'Retrieval Mode (Instant)'}',
                    ),
                    Text(
                      'Search: ${installedEmbedders.isNotEmpty && ragState.hasVectorIndex ? 'Hybrid BM25 + Vector Search' : 'BM25 + Glossary (0 MB)'}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '1. Modes & When to Use',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const ListTile(
              dense: true,
              leading: Icon(LucideIcons.zap),
              title: Text('Retrieval Mode (0 MB • ~1ms)'),
              subtitle: Text(
                'Best for fast, exact shloka & character lookup on any device with zero extra downloads.',
              ),
            ),
            const ListTile(
              dense: true,
              leading: Icon(LucideIcons.search),
              title: Text('Smart Semantic Search (210–310 MB)'),
              subtitle: Text(
                'Finds shlokas by meaning & paraphrases (even without exact words). Everything runs offline.',
              ),
            ),
            const ListTile(
              dense: true,
              leading: Icon(LucideIcons.cpu),
              title: Text('Local AI / Small LLM (271 MB–3.1 GB)'),
              subtitle: Text(
                'Writes natural conversational summaries from retrieved shlokas. First question after launch may take extra seconds to load the model into memory.',
              ),
            ),
            const Divider(height: 24),
            Text(
              '2. Available Embedding Models',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            ...EdgeAiEmbedderPreset.presets.map((p) {
              final installed = installedEmbedders.contains(p.id);
              return ListTile(
                dense: true,
                title: Text(p.displayName),
                subtitle: Text(
                  '${p.approximateSize} • ${p.dimensions}d — ${p.description}',
                ),
                trailing: installed
                    ? Text(
                        'Installed',
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : null,
              );
            }),
            const Divider(height: 24),
            Text(
              '3. Available AI Models (Local LLM)',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            ...EdgeAiModelPreset.presets.map((p) {
              final installed = installedLlms.contains(p.id);
              final isActive = usingLlm && ragState.selectedModelId == p.id;
              return ListTile(
                dense: true,
                title: Text(p.displayName),
                subtitle: Text(
                  '${p.approximateSize} • ${p.recommendedRam} — ${p.description}',
                ),
                trailing: isActive || installed
                    ? Text(
                        isActive ? 'Active' : 'Installed',
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : null,
              );
            }),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(sheetCtx);
                context.pushNamed(kSettingsRoute);
              },
              icon: const Icon(LucideIcons.settings, size: 16),
              label: const Text('Download or Manage Models in Settings'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSessionsSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: BlocBuilder<RagBloc, RagState>(
          builder: (ctx, state) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(LucideIcons.square_pen),
                title: const Text('New Conversation'),
                onTap: () {
                  ctx.read<RagBloc>().add(const NewRagSession());
                  Navigator.pop(sheetCtx);
                },
              ),
              if (state.sessions.isNotEmpty) const Divider(height: 1),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: state.sessions.length,
                  itemBuilder: (itemCtx, idx) {
                    final session = state.sessions[idx];
                    final isActive = session.id == state.activeSessionId;
                    return ListTile(
                      leading: Icon(
                        LucideIcons.message_square,
                        color: isActive
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      title: Text(
                        session.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${session.messages.length} messages',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      selected: isActive,
                      trailing: IconButton(
                        icon: const Icon(LucideIcons.trash, size: 16),
                        onPressed: () => ctx
                            .read<RagBloc>()
                            .add(DeleteRagSession(session.id)),
                      ),
                      onTap: () {
                        ctx.read<RagBloc>().add(SelectRagSession(session.id));
                        Navigator.pop(sheetCtx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final isHindi = lang == 'hi';

    return BlocListener<GitaBloc, GitaState>(
      listenWhen: (prev, curr) =>
          prev.chapters.isEmpty && curr.chapters.isNotEmpty,
      listener: (context, gitaState) {
        context.read<RagBloc>().add(IndexGita(gitaState.chapters));
      },
      child: Scaffold(
        appBar: AppBar(
          actions: [
            IconButton(
              tooltip: 'New chat & history',
              onPressed: () => _showSessionsSheet(context),
              icon: const Icon(LucideIcons.clock),
            ),
            BlocBuilder<RagBloc, RagState>(
              builder: (context, state) => IconButton(
                tooltip: 'AI & Search Guide',
                onPressed: () => _showAiGuideSheet(context, state),
                icon: const Icon(LucideIcons.info),
              ),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: expanded(context)
                  ? 840
                  : (medium(context) ? 680 : double.infinity),
            ),
            child: Column(
              children: [
                Expanded(
                  child: BlocBuilder<RagBloc, RagState>(
                    buildWhen: (prev, curr) =>
                        prev.messages != curr.messages ||
                        prev.isIndexing != curr.isIndexing ||
                        prev.isIndexed != curr.isIndexed ||
                        prev.isGenerating != curr.isGenerating ||
                        prev.engineName != curr.engineName,
                    builder: (context, state) {
                      if (state.isIndexing && !state.isIndexed) {
                        return const Center(
                          child: CircularProgressIndicator.adaptive(),
                        );
                      }
                      if (state.messages.isEmpty) {
                        return _EmptyPromptView(
                          isHindi: isHindi,
                          onSelectPrompt: _submit,
                        );
                      }
                      return ListView.builder(
                        controller: _scrollController,
                        reverse: true,
                        padding: EdgeInsets.symmetric(
                          horizontal: compact(context) ? 12 : 24,
                          vertical: 16,
                        ),
                        itemCount: state.messages.length,
                        itemBuilder: (context, index) {
                          final msgIndex = state.messages.length - 1 - index;
                          return _MessageBubble(
                            message: state.messages[msgIndex],
                            engineName: state.engineName,
                            voiceOutput: _voiceOutput,
                            isStreaming: state.isGenerating &&
                                msgIndex == state.messages.length - 1,
                          );
                        },
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      compact(context) ? 12 : 24,
                      8,
                      compact(context) ? 12 : 24,
                      12,
                    ),
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _voiceInput.isListening,
                      builder: (context, listening, _) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (listening)
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    LucideIcons.mic,
                                    size: 16,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimaryContainer,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      AppLocalizations.of(context)
                                              ?.askGitaListeningPrompt ??
                                          'Listening... speak now',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimaryContainer,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _voiceInput.stop,
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    child: Text(
                                      AppLocalizations.of(context)
                                              ?.askGitaStop ??
                                          'Stop',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _controller,
                                  textInputAction: TextInputAction.send,
                                  onSubmitted: _submit,
                                  decoration: InputDecoration(
                                    hintText: listening
                                        ? (AppLocalizations.of(context)
                                                ?.askGitaListening ??
                                            'Listening...')
                                        : (AppLocalizations.of(context)
                                                ?.askGitaHint ??
                                            'Ask a question or enter a verse (e.g. 2.47)...'),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton.outlined(
                                tooltip: listening
                                    ? (AppLocalizations.of(context)
                                            ?.askGitaStopListening ??
                                        'Stop listening')
                                    : (AppLocalizations.of(context)
                                            ?.askGitaSpeakQuestion ??
                                        'Speak question'),
                                onPressed: () async {
                                  final ok = await _voiceInput.toggleListen(
                                    languageCode: isHindi ? 'hi' : 'en',
                                    onResult: (words, isFinal) {
                                      _controller.text = words;
                                      _controller.selection =
                                          TextSelection.fromPosition(
                                        TextPosition(offset: words.length),
                                      );
                                      if (isFinal && words.trim().isNotEmpty) {
                                        _submit(words);
                                      }
                                    },
                                  );
                                  if (!ok && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          AppLocalizations.of(context)
                                                  ?.askGitaMicDenied ??
                                              'Please allow microphone permission to use voice input',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                icon: Icon(
                                  listening
                                      ? LucideIcons.mic_off
                                      : LucideIcons.mic,
                                  size: 18,
                                  color: listening
                                      ? Theme.of(context).colorScheme.error
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 6),
                              BlocBuilder<RagBloc, RagState>(
                                builder: (context, state) => state.isGenerating
                                    ? IconButton.filledTonal(
                                        tooltip: AppLocalizations.of(context)
                                                ?.askGitaStop ??
                                            'Stop',
                                        onPressed: () => context
                                            .read<RagBloc>()
                                            .add(const CancelRagGeneration()),
                                        icon: const Icon(
                                          LucideIcons.square,
                                          size: 18,
                                        ),
                                      )
                                    : IconButton.filled(
                                        onPressed: () =>
                                            _submit(_controller.text),
                                        icon: const Icon(LucideIcons.send),
                                      ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyPromptView extends StatelessWidget {
  const _EmptyPromptView({
    required this.isHindi,
    required this.onSelectPrompt,
  });

  final bool isHindi;
  final ValueChanged<String> onSelectPrompt;

  @override
  Widget build(BuildContext context) {
    final samples = isHindi
        ? const <String>[
            'कर्मयोग क्या है?',
            '2.47',
            'मन को शांत कैसे रखें?',
          ]
        : const <String>[
            'What does Krishna say about karma?',
            '2.47',
            'How to stay calm in success and failure?',
          ];

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.sparkles,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context)?.askGitaTitle ??
                  (isHindi
                      ? 'ऑफ़लाइन गीता मार्गदर्शन'
                      : 'Local-First Gita Assistant'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)?.askGitaSubtitle ??
                  (isHindi
                      ? 'प्रश्न पूछें और सीधे संबंधित श्लोकों पर जाएँ।'
                      : 'Ask a question and jump directly to cited shlokas.'),
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Text(
              isHindi ? 'आज आप कैसा महसूस कर रहे हैं?' : 'How are you feeling today?',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 12),
            _MoodChips(isHindi: isHindi, onSelectPrompt: onSelectPrompt),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: samples
                  .map(
                    (sample) => ActionChip(
                      label: Text(sample),
                      onPressed: () => onSelectPrompt(sample),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Mood {
  const _Mood({
    required this.icon,
    required this.labelEn,
    required this.labelHi,
    required this.promptEn,
    required this.promptHi,
  });

  final IconData icon;
  final String labelEn;
  final String labelHi;
  final String promptEn;
  final String promptHi;
}

const _moods = <_Mood>[
  _Mood(
    icon: LucideIcons.cloud_rain,
    labelEn: 'Anxious',
    labelHi: 'चिंतित',
    promptEn:
        "I'm feeling anxious and overwhelmed. What does the Gita say about finding peace?",
    promptHi: 'मैं चिंतित और बेचैन महसूस कर रहा हूँ। गीता शांति पाने के बारे में क्या कहती है?',
  ),
  _Mood(
    icon: LucideIcons.flame,
    labelEn: 'Angry',
    labelHi: 'क्रोधित',
    promptEn:
        "I'm struggling with anger. How does Krishna advise us to control anger?",
    promptHi: 'मुझे गुस्सा नियंत्रित करने में कठिनाई हो रही है। कृष्ण क्रोध पर नियंत्रण के बारे में क्या सलाह देते हैं?',
  ),
  _Mood(
    icon: LucideIcons.compass,
    labelEn: 'Lost',
    labelHi: 'भ्रमित',
    promptEn:
        'I feel lost and unsure about my path. What guidance does the Gita give on finding purpose?',
    promptHi: 'मुझे अपने मार्ग को लेकर उलझन है। गीता जीवन का उद्देश्य खोजने पर क्या मार्गदर्शन देती है?',
  ),
  _Mood(
    icon: LucideIcons.heart,
    labelEn: 'Grateful',
    labelHi: 'आभारी',
    promptEn:
        "I'm feeling grateful today. What does the Gita say about gratitude and contentment?",
    promptHi: 'मैं आज आभारी महसूस कर रहा हूँ। गीता कृतज्ञता और संतोष के बारे में क्या कहती है?',
  ),
  _Mood(
    icon: LucideIcons.heart_handshake,
    labelEn: 'Grieving',
    labelHi: 'शोकाकुल',
    promptEn:
        'I am grieving a loss. What does Krishna teach about dealing with grief and loss?',
    promptHi: 'मुझे किसी की हानि का दुख है। कृष्ण दुख से निपटने के बारे में क्या सिखाते हैं?',
  ),
];

class _MoodChips extends StatelessWidget {
  const _MoodChips({
    required this.isHindi,
    required this.onSelectPrompt,
  });

  final bool isHindi;
  final ValueChanged<String> onSelectPrompt;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: _moods
          .map(
            (mood) => ActionChip(
              avatar: Icon(mood.icon, size: 16),
              label: Text(isHindi ? mood.labelHi : mood.labelEn),
              onPressed: () => onSelectPrompt(
                isHindi ? mood.promptHi : mood.promptEn,
              ),
            ),
          )
          .toList(),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.engineName,
    required this.voiceOutput,
    this.isStreaming = false,
  });

  final RagMessage message;
  final String engineName;
  final VoiceOutputService voiceOutput;
  final bool isStreaming;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isUser = message.isUser;
    final isHindi = Localizations.localeOf(context).languageCode == 'hi';

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(
          maxWidth: expanded(context)
              ? 680
              : (medium(context)
                  ? 540
                  : MediaQuery.sizeOf(context).width * 0.88),
        ),
        decoration: BoxDecoration(
          color:
              isUser ? colors.primaryContainer : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser) ...[
              _ReasoningTrace(
                message: message,
                engineName: engineName,
                isStreaming: isStreaming,
                isHindi: isHindi,
              ),
              const SizedBox(height: 10),
            ],
            if (!isUser && isStreaming)
              BlocSelector<RagBloc, RagState, String>(
                selector: (s) => s.streamingText,
                builder: (context, liveText) {
                  if (liveText.isEmpty) {
                    final l10n = AppLocalizations.of(context);
                    final label = message.citations.isEmpty
                        ? (l10n?.askGitaSearching ?? 'Searching 701 shlokas...')
                        : (l10n?.askGitaThinking(engineName) ??
                            'Contemplating...');
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          const SizedBox(width: 6),
                          _LiveElapsedText(
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: colors.primary),
                          ),
                          _BlinkingCursor(color: colors.primary),
                        ],
                      ),
                    );
                  }
                  return SelectableText.rich(
                    TextSpan(
                      text: liveText,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colors.onSurface,
                          ),
                      children: [
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: _BlinkingCursor(color: colors.primary),
                        ),
                      ],
                    ),
                  );
                },
              )
            else if (message.text.isNotEmpty)
              SelectableText(
                message.text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color:
                          isUser ? colors.onPrimaryContainer : colors.onSurface,
                    ),
              ),
            if (!isUser &&
                ((!isStreaming && message.text.isNotEmpty) ||
                    message.citations.isNotEmpty)) ...[
              const SizedBox(height: 8),
              _CitationsAndActions(
                message: message,
                voiceOutput: voiceOutput,
                isStreaming: isStreaming,
                isHindi: isHindi,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _ShareAction { image, text }

class _CitationsAndActions extends StatefulWidget {
  const _CitationsAndActions({
    required this.message,
    required this.voiceOutput,
    required this.isStreaming,
    required this.isHindi,
  });

  final RagMessage message;
  final VoiceOutputService voiceOutput;
  final bool isStreaming;
  final bool isHindi;

  @override
  State<_CitationsAndActions> createState() => _CitationsAndActionsState();
}

class _CitationsAndActionsState extends State<_CitationsAndActions> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final citations = widget.message.citations;
    final showActions = !widget.isStreaming && widget.message.text.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (citations.isNotEmpty)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.book_open,
                          size: 14,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '${AppLocalizations.of(context)?.askGitaRetrievedShlokas ?? 'Sources'} (${citations.length})',
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          _expanded
                              ? LucideIcons.chevron_up
                              : LucideIcons.chevron_down,
                          size: 14,
                          color: colors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              const Spacer(),
            if (showActions) ...[
              ValueListenableBuilder<String?>(
                valueListenable: widget.voiceOutput.speakingText,
                builder: (context, activeText, _) {
                  final isSpeaking = activeText == widget.message.text.trim();
                  return IconButton(
                    tooltip: isSpeaking
                        ? (AppLocalizations.of(context)?.askGitaStopSpeaking ??
                            'Stop speaking')
                        : (AppLocalizations.of(context)?.askGitaSpeak ??
                            'Speak'),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    onPressed: () => widget.voiceOutput.toggleSpeak(
                      widget.message.text,
                      languageCode: widget.isHindi ? 'hi' : 'en',
                      preferredVoice:
                          context.read<RagBloc>().state.selectedTtsVoice,
                    ),
                    icon: Icon(
                      isSpeaking ? LucideIcons.volume_x : LucideIcons.volume_2,
                      size: 16,
                      color:
                          isSpeaking ? colors.primary : colors.onSurfaceVariant,
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: AppLocalizations.of(context)?.askGitaCopy ?? 'Copy',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 32,
                  minHeight: 32,
                ),
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: widget.message.text),
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context)?.askGitaCopied ??
                              'Copied',
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                },
                icon: Icon(
                  LucideIcons.copy,
                  size: 15,
                  color: colors.onSurfaceVariant,
                ),
              ),
              PopupMenuButton<_ShareAction>(
                tooltip: 'Share',
                padding: EdgeInsets.zero,
                icon: Icon(
                  LucideIcons.share,
                  size: 15,
                  color: colors.onSurfaceVariant,
                ),
                onSelected: (action) async {
                  final refs = citations.map((c) => c.citation).join(', ');

                  if (action == _ShareAction.image) {
                    await ShareCardSheet.show(
                      context,
                      reference: refs.isEmpty ? 'Gita AI' : refs,
                      sanskrit: widget.message.text.trim(),
                      translation: citations.isEmpty
                          ? ''
                          : citations.first.shloka.shlok ?? '',
                      footer: 'Shared via Gita AI',
                      fileName: 'gita-ai-answer.png',
                      shareText: 'https://shrimadbhagavadgita.web.app',
                      isHindi: widget.isHindi,
                    );
                    return;
                  }

                  final shareText = [
                    widget.message.text.trim(),
                    if (refs.isNotEmpty) '',
                    if (refs.isNotEmpty) 'References: $refs',
                    '',
                    'https://shrimadbhagavadgita.web.app',
                  ].join('\n');
                  if (kIsWeb) {
                    await Clipboard.setData(ClipboardData(text: shareText));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(context)?.askGitaCopied ??
                                'Copied',
                          ),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    }
                    return;
                  }
                  await SharePlus.instance.share(
                    ShareParams(text: shareText, subject: 'Gita AI'),
                  );
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _ShareAction.image,
                    child: Row(
                      children: [
                        Icon(LucideIcons.image),
                        SizedBox(width: 12.0),
                        Text('Share as image'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: _ShareAction.text,
                    child: Row(
                      children: [
                        Icon(LucideIcons.type),
                        SizedBox(width: 12.0),
                        Text('Share as text'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        if (_expanded && citations.isNotEmpty) ...[
          const SizedBox(height: 4),
          ...citations.map((item) {
            final verse = item.shloka.verseNumber ?? 1;
            final meaning = widget.isHindi
                ? (item.shloka.htsrsd ??
                    item.shloka.htstma ??
                    item.shloka.etsga ??
                    '')
                : (item.shloka.etsga ??
                    item.shloka.etssa ??
                    item.shloka.englishmeaning ??
                    '');
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Material(
                color: colors.surface,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => context.pushNamed(
                    kVerseRoute,
                    pathParameters: {
                      'chapter': '${item.chapterNumber}',
                      'verse': '$verse',
                    },
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.book_open,
                          size: 14,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.citation} • ${item.chapterName}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                meaning.trim(),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(LucideIcons.chevron_right, size: 14),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _BlinkingCursor extends StatefulWidget {
  const _BlinkingCursor({required this.color});

  final Color color;

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        margin: const EdgeInsets.only(left: 3),
        width: 7,
        height: 16,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _ReasoningTrace extends StatelessWidget {
  const _ReasoningTrace({
    required this.message,
    required this.engineName,
    required this.isStreaming,
    required this.isHindi,
  });

  final RagMessage message;
  final String engineName;
  final bool isStreaming;
  final bool isHindi;

  static String _fmtMs(int ms) {
    if (ms < 1000) return '${ms}ms';
    return '${(ms / 1000).toStringAsFixed(1)}s';
  }

  static String _fmtPerf(RagMessage message) {
    final genMs = message.generationMs ?? 0;
    final ttft = message.ttftMs;
    final tokens = message.tokenCount ?? 0;
    if (ttft == null || tokens <= 1) return _fmtMs(genMs);
    final decodeMs = (genMs - ttft).clamp(1, 1 << 30);
    final tps = (tokens / (decodeMs / 1000.0)).toStringAsFixed(1);
    return '${_fmtMs(genMs)} • TTFT ${_fmtMs(ttft)} • $tps tok/s';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final retMs = message.retrievalMs;
    final genMs = message.generationMs;
    final isCached = !isStreaming &&
        engineName != 'Retrieval Mode' &&
        genMs == 0 &&
        message.citations.isNotEmpty &&
        message.text.isNotEmpty;

    final l10n = AppLocalizations.of(context);
    final headerText = isStreaming
        ? (retMs == null
            ? (l10n?.askGitaSearching ?? 'Searching 701 shlokas...')
            : (message.text.isEmpty
                ? (l10n?.askGitaThinking(engineName) ??
                    'Thinking with $engineName...')
                : (l10n?.askGitaStreaming(engineName) ??
                    'Streaming from $engineName...')))
        : (isCached
            ? (l10n?.askGitaCached ?? 'Cached • instant')
            : (isHindi
                ? 'खोज ${_fmtMs(retMs ?? 0)} • उत्तर ${_fmtPerf(message)}'
                : 'Retrieved ${_fmtMs(retMs ?? 0)} • ${_fmtPerf(message)}'));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isStreaming ? LucideIcons.loader : LucideIcons.terminal,
                size: 14,
                color: colors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  headerText,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.6,
                        wordSpacing: 1.6,
                      ),
                ),
              ),
            ],
          ),
          if (isStreaming || retMs != null) ...[
            const SizedBox(height: 4),
            if (retMs == null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      '• search_gita(topK: 4) • ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            letterSpacing: 1.6,
                            wordSpacing: 1.6,
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ),
                  _LiveElapsedText(
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          letterSpacing: 1.6,
                          color: colors.primary,
                        ),
                  ),
                ],
              )
            else
              Text(
                '✓ search_gita → ${message.citations.map((c) => c.citation).join(', ')} (${_fmtMs(retMs)})',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      letterSpacing: 1.6,
                      wordSpacing: 1.6,
                      color: colors.onSurfaceVariant,
                    ),
              ),
            if (retMs != null)
              isStreaming
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            message.text.isEmpty
                                ? '• $engineName.prefill() • '
                                : '• $engineName.stream() • ',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  letterSpacing: 1.6,
                                  wordSpacing: 1.6,
                                  color: colors.onSurfaceVariant,
                                ),
                          ),
                        ),
                        _LiveElapsedText(
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    letterSpacing: 1.6,
                                    color: colors.primary,
                                  ),
                        ),
                      ],
                    )
                  : Text(
                      '✓ $engineName (${_fmtMs(genMs ?? 0)})',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            letterSpacing: 1.6,
                            wordSpacing: 1.6,
                            color: colors.onSurfaceVariant,
                          ),
                    ),
          ],
        ],
      ),
    );
  }
}

class _LiveElapsedText extends StatefulWidget {
  const _LiveElapsedText({this.style});

  final TextStyle? style;

  @override
  State<_LiveElapsedText> createState() => _LiveElapsedTextState();
}

class _LiveElapsedTextState extends State<_LiveElapsedText> {
  final Stopwatch _stopwatch = Stopwatch()..start();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final secs = (_stopwatch.elapsedMilliseconds / 1000).toStringAsFixed(1);
    return Text('${secs}s', style: widget.style);
  }
}
