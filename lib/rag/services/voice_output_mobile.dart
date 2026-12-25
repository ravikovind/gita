import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// OS-native Text-to-Speech wrapper for mobile and desktop platforms.
class VoiceOutputService {
  VoiceOutputService() {
    if (!_isSupported) return;
    _init();
  }

  final FlutterTts _tts = FlutterTts();

  bool get _isSupported => defaultTargetPlatform != TargetPlatform.linux;

  Future<void> _init() async {
    try {
      await _tts.setSpeechRate(0.5);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _tts
        ..setCompletionHandler(() => speakingText.value = null)
        ..setCancelHandler(() => speakingText.value = null)
        ..setErrorHandler((_) => speakingText.value = null);
    } catch (_) {}
  }

  /// Holds the text currently being spoken, or `null` when idle.
  final ValueNotifier<String?> speakingText = ValueNotifier<String?>(null);

  Future<List<Map<String, String>>> getVoices({String? languageCode}) async {
    if (!_isSupported) return const <Map<String, String>>[];
    try {
      final raw = await _tts.getVoices;
      if (raw is! List) return const <Map<String, String>>[];
      final voices = <Map<String, String>>[];
      for (final item in raw) {
        if (item is! Map) continue;
        final name = item['name']?.toString() ?? '';
        final locale = item['locale']?.toString() ?? '';
        if (name.isEmpty || locale.isEmpty) continue;
        if (languageCode != null &&
            !locale.toLowerCase().startsWith(languageCode.toLowerCase())) {
          continue;
        }
        voices.add(<String, String>{'name': name, 'locale': locale});
      }
      voices.sort((a, b) => a['name']!.compareTo(b['name']!));
      return voices;
    } catch (_) {
      return const <Map<String, String>>[];
    }
  }

  Future<void> toggleSpeak(
    String text, {
    String languageCode = 'en',
    Map<String, String>? preferredVoice,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return;

    if (speakingText.value == clean) {
      await stop();
      return;
    }

    await stop();
    if (!_isSupported) return;
    speakingText.value = clean;

    try {
      if (preferredVoice != null &&
          preferredVoice['name'] != null &&
          preferredVoice['locale'] != null) {
        await _tts.setVoice(preferredVoice);
      } else {
        await _tts.setLanguage(languageCode == 'hi' ? 'hi-IN' : 'en-US');
      }
      final res = await _tts.speak(clean);
      if (res != 1) {
        speakingText.value = null;
      }
    } catch (_) {
      speakingText.value = null;
    }
  }

  Future<void> stop() async {
    speakingText.value = null;
    if (!_isSupported) return;
    try {
      await _tts.stop();
    } catch (_) {}
  }

  void dispose() {
    if (_isSupported) {
      _tts.stop().catchError((_) {});
    }
    speakingText.dispose();
  }
}
