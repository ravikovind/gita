import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// OS-native Text-to-Speech wrapper for reading Gita answers aloud.
class VoiceOutputService {
  VoiceOutputService() {
    _tts
      ..setSpeechRate(0.5)
      ..setVolume(1.0)
      ..setPitch(1.0)
      ..setCompletionHandler(() => speakingText.value = null)
      ..setCancelHandler(() => speakingText.value = null)
      ..setErrorHandler((_) => speakingText.value = null);
  }

  final FlutterTts _tts = FlutterTts();

  /// Holds the text currently being spoken, or `null` when idle.
  final ValueNotifier<String?> speakingText = ValueNotifier<String?>(null);

  /// Fetches available OS TTS voices filtered optionally by [languageCode] (`en` / `hi`).
  Future<List<Map<String, String>>> getVoices({String? languageCode}) async {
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
    speakingText.value = clean;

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
  }

  Future<void> stop() async {
    speakingText.value = null;
    await _tts.stop();
  }

  void dispose() {
    _tts.stop();
    speakingText.dispose();
  }
}
