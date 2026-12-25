// @dart=3.3
import 'dart:js_interop';

import 'package:flutter/foundation.dart';

@JS('window.speechSynthesis')
external _SpeechSynthesis? get _speechSynthesis;

extension type _SpeechSynthesis(JSObject _) implements JSObject {
  external void speak(_SpeechSynthesisUtterance utterance);
  external void cancel();
}

@JS('SpeechSynthesisUtterance')
extension type _SpeechSynthesisUtterance._(JSObject _) implements JSObject {
  external factory _SpeechSynthesisUtterance(String text);
  external set lang(String value);
  external set rate(num value);
  external set onend(JSFunction? value);
  external set onerror(JSFunction? value);
}

/// Wasm-compatible Web Speech API Text-to-Speech wrapper.
class VoiceOutputService {
  /// Holds the text currently being spoken, or `null` when idle.
  final ValueNotifier<String?> speakingText = ValueNotifier<String?>(null);

  Future<List<Map<String, String>>> getVoices({String? languageCode}) async =>
      const <Map<String, String>>[];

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
    final synth = _speechSynthesis;
    if (synth == null) return;

    speakingText.value = clean;
    final utterance = _SpeechSynthesisUtterance(clean)
      ..lang = languageCode == 'hi' ? 'hi-IN' : 'en-US'
      ..rate = 0.95
      ..onend = (() {
        speakingText.value = null;
      }).toJS
      ..onerror = (() {
        speakingText.value = null;
      }).toJS;
    synth.speak(utterance);
  }

  Future<void> stop() async {
    speakingText.value = null;
    _speechSynthesis?.cancel();
  }

  void dispose() {
    _speechSynthesis?.cancel();
    speakingText.dispose();
  }
}
