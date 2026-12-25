// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get app => 'श्रीमद् भगवद् गीता';

  @override
  String chapter(Object chapterNumber) {
    return 'अध्याय $chapterNumber';
  }

  @override
  String shloka(Object shlokaNumber) {
    return 'श्लोक $shlokaNumber';
  }

  @override
  String get read => 'पढ़ें';

  @override
  String get allShlokas => 'श्लोक सूची';

  @override
  String get meaning => 'अर्थ';

  @override
  String get summary => 'सार';

  @override
  String get commentary => 'टिप्पणी';

  @override
  String get translation => 'अनुवाद';

  @override
  String get notFound =>
      'प्रिय मित्र,\nआप जिस पृष्ठ की तलाश कर रहे हैं वह मौजूद नहीं है।';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get webVersion => 'वेब संस्करण';

  @override
  String get about => 'हमारे बारे में जानें';

  @override
  String get theme => 'थीम';

  @override
  String get themeLight => 'उज्ज्वल';

  @override
  String get themeDark => 'अंधेरा';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get fontSize => 'फ़ॉन्ट आकार';

  @override
  String get fontSizeSmall => 'छोटा';

  @override
  String get fontSizeNormal => 'सामान्य';

  @override
  String get fontSizeLarge => 'बड़ा';

  @override
  String get fontSizeXl => 'बहुत बड़ा';

  @override
  String get language => 'भाषा';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get languageEnglish => 'अंग्रेज़ी';

  @override
  String get rateThisApp => 'इस ऐप को रेट करें';

  @override
  String get reportProblem => 'समस्या की सूचना दें';

  @override
  String get shareThisApp => 'इस ऐप को साझा करें';

  @override
  String get privacyPolicy => 'गोपनीयता नीति';

  @override
  String get termsOfService => 'सेवा की शर्तें';

  @override
  String get license => 'लाइसेंस';

  @override
  String get contactUs => 'संपर्क करें';

  @override
  String get contribute => 'योगदान दें';

  @override
  String get askGita => 'गीता से पूछें';

  @override
  String get askGitaClear => 'चैट साफ़ करें';

  @override
  String get askGitaHint => 'गीता से कोई प्रश्न पूछें या 2.47 लिखें...';

  @override
  String get askGitaTitle => 'ऑफ़लाइन गीता मार्गदर्शन';

  @override
  String get askGitaSubtitle => 'प्रश्न पूछें और सीधे संबंधित श्लोकों पर जाएँ।';

  @override
  String get localAiTitle => 'लोकल AI (स्मॉल LLM)';

  @override
  String get localAiSubtitleEmpty => 'वैकल्पिक ऑफ़लाइन GGUF मॉडल';

  @override
  String get localAiEnable => 'लोकल LLM मोड चालू करें';

  @override
  String get localAiDownload => 'डाउनलोड करें';

  @override
  String get localAiDisclaimer =>
      'ऑन-डिवाइस AI के उत्तर की सटीकता और गति बदल सकती है। कृपया उद्धृत श्लोकों से सत्यापित करें।';

  @override
  String get askGitaStop => 'रोकें';

  @override
  String get askGitaSpeak => 'सुनें';

  @override
  String get askGitaStopSpeaking => 'बंद करें';

  @override
  String get askGitaCopy => 'कॉपी करें';

  @override
  String get askGitaCopied => 'कॉपी किया गया';

  @override
  String get askGitaListening => 'सुन रहे हैं...';

  @override
  String get askGitaListeningPrompt => 'सुन रहे हैं... अब बोलें';

  @override
  String get askGitaSpeakQuestion => 'बोलकर पूछें';

  @override
  String get askGitaStopListening => 'सुनना बंद करें';

  @override
  String get askGitaMicDenied => 'कृपया माइक्रोफ़ोन की अनुमति दें';

  @override
  String get askGitaRetrievedShlokas => 'संबंधित श्लोक';

  @override
  String get askGitaSearching => '701 श्लोक खोजे जा रहे हैं...';

  @override
  String get askGitaCached => 'कैश से तुरंत उत्तर';

  @override
  String get askGitaManageModels => 'मॉडल प्रबंधित और डाउनलोड करें';

  @override
  String get voiceSettingsTitle => 'वॉइस और स्पीच सेटिंग्स';

  @override
  String get voiceMicReady => 'माइक तैयार है';

  @override
  String get voiceGrantMic => 'माइक अनुमति दें';

  @override
  String get voiceOutputLabel => 'वॉइस आउटपुट (TTS)';

  @override
  String get voiceSystemDefault => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get voiceTest => 'आवाज़ जांचें';

  @override
  String askGitaThinking(String engine) {
    return '$engine सोच रहा है...';
  }

  @override
  String askGitaStreaming(String engine) {
    return '$engine उत्तर लिख रहा है...';
  }
}
