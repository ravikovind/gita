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
}
