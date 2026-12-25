import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// OS-native Speech-to-Text wrapper for voice questions (`en_IN` / `hi_IN`).
class VoiceInputService {
  final SpeechToText _stt = SpeechToText();
  bool _initialized = false;

  /// Whether the microphone is actively listening.
  final ValueNotifier<bool> isListening = ValueNotifier<bool>(false);

  bool get _isSupported => defaultTargetPlatform != TargetPlatform.linux;

  /// Initializes speech recognition and checks microphone permission.
  Future<bool> ensureMicPermission() async {
    if (!_isSupported) return false;
    try {
      if (_initialized) return await _stt.hasPermission;
      _initialized = await _stt.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            isListening.value = false;
          }
        },
        onError: (_) => isListening.value = false,
      );
      return _initialized;
    } catch (_) {
      return false;
    }
  }

  Future<bool> toggleListen({
    required void Function(String words, bool isFinal) onResult,
    String languageCode = 'en',
  }) async {
    if (isListening.value) {
      await stop();
      return true;
    }

    if (!await ensureMicPermission()) return false;

    isListening.value = true;
    await _stt.listen(
      onResult: (result) {
        onResult(result.recognizedWords, result.finalResult);
        if (result.finalResult) {
          isListening.value = false;
        }
      },
      listenOptions: SpeechListenOptions(
        localeId: languageCode == 'hi' ? 'hi_IN' : 'en_IN',
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        cancelOnError: true,
        autoPunctuation: true,
      ),
    );
    return true;
  }

  Future<void> stop() async {
    isListening.value = false;
    if (!_isSupported) return;
    try {
      await _stt.stop();
    } catch (_) {}
  }

  void dispose() {
    _stt.stop();
    isListening.dispose();
  }
}
