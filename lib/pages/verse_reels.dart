import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/route/routes.dart';
import 'package:gita/data/models/chapter.dart';
import 'package:gita/data/models/shloka.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/rag/services/voice_output_service.dart';
import 'package:gita/widgets/share_card_sheet.dart';
import 'package:go_router/go_router.dart';

String _sanskritOf(Shloka shloka) => (shloka.shlok ?? '').trim();

String _translationOf(Shloka shloka, Locale locale) {
  final text = locale.languageCode == 'hi'
      ? (shloka.htsrsd ?? shloka.htstma ?? shloka.etsga ?? '')
      : (shloka.etsga ?? shloka.etssa ?? shloka.englishmeaning ?? '');
  return text.trim();
}

/// Enough time to read the Sanskrit and the translation at a comfortable
/// pace, not a fixed clock: longer verses get more time on screen.
/// ~2 words/sec reading speed, plus a random 2-6s buffer so narration
/// (whose actual duration we don't know ahead of time) isn't cut off
/// mid-sentence, clamped so short verses don't flash by and long ones
/// don't stall the feed.
Duration _autoAdvanceDurationFor(String sanskrit, String translation) {
  int wordCount(String text) =>
      text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  final words = wordCount(sanskrit) + wordCount(translation);
  final buffer = 2 + Random().nextInt(5); // 2-6s inclusive
  final seconds = (words / 2.0 + buffer).clamp(8, 36);
  return Duration(seconds: seconds.round());
}

class _ReelItem {
  const _ReelItem(this.chapter, this.shloka);
  final Chapter chapter;
  final Shloka shloka;
}

/// A vertically swipeable, auto-advancing feed of verses: animated
/// background, narrated translation, and a share-as-image shortcut on
/// each card. The short-form-video ("Reels") pattern applied to verses.
class VerseReelsPage extends StatefulWidget {
  const VerseReelsPage({super.key});

  @override
  State<VerseReelsPage> createState() => _VerseReelsPageState();
}

class _VerseReelsPageState extends State<VerseReelsPage> {
  final _pageController = PageController();
  final _voiceOutput = VoiceOutputService();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    _voiceOutput.dispose();
    super.dispose();
  }

  void _advance(int itemCount) {
    if (_currentIndex >= itemCount - 1) return;
    _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final chapters = context.watch<GitaBloc>().state.chapters;
    final items = <_ReelItem>[
      for (final chapter in chapters)
        for (final shloka in chapter.shlokas) _ReelItem(chapter, shloka),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: items.isEmpty
          ? const Center(child: CircularProgressIndicator.adaptive())
          : Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  scrollDirection: Axis.vertical,
                  itemCount: items.length,
                  onPageChanged: (index) =>
                      setState(() => _currentIndex = index),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _ReelCard(
                      key: ValueKey('${item.chapter.chapterNumber}-${item.shloka.verseNumber}'),
                      item: item,
                      locale: locale,
                      isActive: index == _currentIndex,
                      voiceOutput: _voiceOutput,
                      onFinished: () => _advance(items.length),
                    );
                  },
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: SafeArea(
                    child: IconButton(
                      icon: const Icon(LucideIcons.x, color: Colors.white),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ReelCard extends StatefulWidget {
  const _ReelCard({
    super.key,
    required this.item,
    required this.locale,
    required this.isActive,
    required this.voiceOutput,
    required this.onFinished,
  });

  final _ReelItem item;
  final Locale locale;
  final bool isActive;
  final VoiceOutputService voiceOutput;
  final VoidCallback onFinished;

  @override
  State<_ReelCard> createState() => _ReelCardState();
}

class _ReelCardState extends State<_ReelCard>
    with TickerProviderStateMixin {
  late final AnimationController _kenBurns = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat(reverse: true);
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  )..addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onFinished();
    });

  bool _paused = false;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) _play();
  }

  @override
  void didUpdateWidget(covariant _ReelCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) _play();
    if (!widget.isActive && oldWidget.isActive) _pause(resetProgress: true);
  }

  void _play() {
    _paused = false;
    final sanskrit = _sanskritOf(widget.item.shloka);
    final translation = _translationOf(widget.item.shloka, widget.locale);
    _progress
      ..duration = _autoAdvanceDurationFor(sanskrit, translation)
      ..reset()
      ..forward();
    if (translation.isNotEmpty) {
      widget.voiceOutput.toggleSpeak(
        translation,
        languageCode: widget.locale.languageCode == 'hi' ? 'hi' : 'en',
      );
    }
  }

  void _pause({bool resetProgress = false}) {
    _paused = true;
    _progress.stop();
    if (resetProgress) _progress.reset();
    widget.voiceOutput.stop();
  }

  void _togglePause() {
    setState(() {
      if (_paused) {
        _paused = false;
        _progress.forward();
      } else {
        _paused = true;
        _progress.stop();
        widget.voiceOutput.stop();
      }
    });
  }

  @override
  void dispose() {
    _kenBurns.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chapter = widget.item.chapter;
    final shloka = widget.item.shloka;
    final number = chapter.chapterNumber ?? 0;
    final verse = shloka.verseNumber ?? 0;
    final sanskrit = _sanskritOf(shloka);
    final translation = _translationOf(shloka, widget.locale);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _togglePause,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _kenBurns,
            builder: (context, child) => Transform.scale(
              scale: 1.0 + (_kenBurns.value * 0.15),
              child: child,
            ),
            child: Opacity(
              opacity: 0.35,
              child: Image.asset('gita/krishna.png', fit: BoxFit.cover),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.75),
                  Colors.black.withValues(alpha: 0.4),
                  Colors.black.withValues(alpha: 0.85),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _progress,
                    builder: (context, _) => LinearProgressIndicator(
                      value: _progress.value,
                      minHeight: 3,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Chapter $number · Verse $verse',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    sanskrit,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          height: 1.5,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    translation,
                    textAlign: TextAlign.center,
                    maxLines: 6,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          height: 1.4,
                        ),
                  ),
                  const Spacer(flex: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(
                          _paused ? LucideIcons.play : LucideIcons.pause,
                          color: Colors.white,
                        ),
                        onPressed: _togglePause,
                      ),
                      ValueListenableBuilder<String?>(
                        valueListenable: widget.voiceOutput.speakingText,
                        builder: (context, speaking, _) => IconButton(
                          icon: Icon(
                            speaking != null
                                ? LucideIcons.volume_x
                                : LucideIcons.volume_2,
                            color: Colors.white,
                          ),
                          onPressed: () => widget.voiceOutput.toggleSpeak(
                            translation,
                            languageCode:
                                widget.locale.languageCode == 'hi'
                                    ? 'hi'
                                    : 'en',
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(LucideIcons.share,
                            color: Colors.white),
                        onPressed: () => ShareCardSheet.show(
                          context,
                          reference: 'Chapter $number · Verse $verse',
                          sanskrit: sanskrit,
                          translation: translation,
                          footer: 'Shared via Gita AI',
                          fileName: 'gita-reel-$number-$verse.png',
                          shareText:
                              'https://shrimadbhagavadgita.web.app/chapter/$number/verse/$verse',
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => context.pushNamed(
                          kVerseRoute,
                          pathParameters: {
                            'chapter': number.toString(),
                            'verse': verse.toString(),
                          },
                        ),
                        icon: const Icon(LucideIcons.book_open,
                            color: Colors.white),
                        label: const Text(
                          'Read',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
