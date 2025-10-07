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
}
