// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get app => 'Srimad Bhagavad Gita';

  @override
  String chapter(Object chapterNumber) {
    return 'Chapter $chapterNumber';
  }

  @override
  String shloka(Object shlokaNumber) {
    return 'Shloka $shlokaNumber';
  }

  @override
  String get read => 'Read';

  @override
  String get allShlokas => 'All Shlokas';

  @override
  String get meaning => 'Meaning';

  @override
  String get summary => 'Summary';

  @override
  String get commentary => 'Commentary';

  @override
  String get translation => 'Translation';

  @override
  String get notFound =>
      'Dear Friend,\nThe page you are looking for does not exist.';

  @override
  String get settings => 'Settings';

  @override
  String get webVersion => 'Web Version';

  @override
  String get about => 'About us';

  @override
  String get theme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get fontSize => 'Font Size';

  @override
  String get fontSizeSmall => 'Small';

  @override
  String get fontSizeNormal => 'Normal';

  @override
  String get fontSizeLarge => 'Large';

  @override
  String get fontSizeXl => 'Extra Large';

  @override
  String get language => 'Language';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get languageEnglish => 'English';

  @override
  String get rateThisApp => 'Rate this app';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get shareThisApp => 'Share this app';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get license => 'License';

  @override
  String get contactUs => 'Contact Us';

  @override
  String get contribute => 'Contribute';

  @override
  String get askGita => 'Ask Gita';

  @override
  String get askGitaClear => 'Clear chat';

  @override
  String get askGitaHint => 'Ask a question or enter a verse (e.g. 2.47)...';

  @override
  String get askGitaTitle => 'Local-First Gita Assistant';

  @override
  String get askGitaSubtitle =>
      'Ask a question and jump directly to cited shlokas.';

  @override
  String get localAiTitle => 'Local AI (Small LLM)';

  @override
  String get localAiSubtitleEmpty => 'Optional offline GGUF model';

  @override
  String get localAiEnable => 'Enable Local LLM Mode';

  @override
  String get localAiDownload => 'Download';

  @override
  String get localAiDisclaimer =>
      'On-device AI responses may vary in accuracy and speed. Always verify with the cited shlokas.';

  @override
  String get askGitaStop => 'Stop';

  @override
  String get askGitaSpeak => 'Speak';

  @override
  String get askGitaStopSpeaking => 'Stop speaking';

  @override
  String get askGitaCopy => 'Copy';

  @override
  String get askGitaCopied => 'Copied';

  @override
  String get askGitaListening => 'Listening...';

  @override
  String get askGitaListeningPrompt => 'Listening... speak now';

  @override
  String get askGitaSpeakQuestion => 'Speak question';

  @override
  String get askGitaStopListening => 'Stop listening';

  @override
  String get askGitaMicDenied =>
      'Please allow microphone permission to use voice input';

  @override
  String get askGitaRetrievedShlokas => 'Retrieved Shlokas';

  @override
  String get askGitaSearching => 'Searching 701 shlokas...';

  @override
  String get askGitaCached => 'Cached • instant';

  @override
  String get askGitaManageModels => 'Manage & Download Models';

  @override
  String get voiceSettingsTitle => 'Voice & Speech Settings';

  @override
  String get voiceMicReady => 'Mic Ready';

  @override
  String get voiceGrantMic => 'Grant Mic';

  @override
  String get voiceOutputLabel => 'Voice Output (TTS)';

  @override
  String get voiceSystemDefault => 'System Default';

  @override
  String get voiceTest => 'Test voice';

  @override
  String askGitaThinking(String engine) {
    return 'Thinking with $engine...';
  }

  @override
  String askGitaStreaming(String engine) {
    return 'Streaming from $engine...';
  }
}
