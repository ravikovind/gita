import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi')
  ];

  /// No description provided for @app.
  ///
  /// In en, this message translates to:
  /// **'Srimad Bhagavad Gita'**
  String get app;

  /// No description provided for @chapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter {chapterNumber}'**
  String chapter(Object chapterNumber);

  /// No description provided for @shloka.
  ///
  /// In en, this message translates to:
  /// **'Shloka {shlokaNumber}'**
  String shloka(Object shlokaNumber);

  /// No description provided for @read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read;

  /// No description provided for @allShlokas.
  ///
  /// In en, this message translates to:
  /// **'All Shlokas'**
  String get allShlokas;

  /// No description provided for @meaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get meaning;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @commentary.
  ///
  /// In en, this message translates to:
  /// **'Commentary'**
  String get commentary;

  /// No description provided for @translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'Dear Friend,\nThe page you are looking for does not exist.'**
  String get notFound;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @webVersion.
  ///
  /// In en, this message translates to:
  /// **'Web Version'**
  String get webVersion;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About us'**
  String get about;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @fontSize.
  ///
  /// In en, this message translates to:
  /// **'Font Size'**
  String get fontSize;

  /// No description provided for @fontSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get fontSizeSmall;

  /// No description provided for @fontSizeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get fontSizeNormal;

  /// No description provided for @fontSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get fontSizeLarge;

  /// No description provided for @fontSizeXl.
  ///
  /// In en, this message translates to:
  /// **'Extra Large'**
  String get fontSizeXl;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get languageHindi;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @rateThisApp.
  ///
  /// In en, this message translates to:
  /// **'Rate this app'**
  String get rateThisApp;

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// No description provided for @shareThisApp.
  ///
  /// In en, this message translates to:
  /// **'Share this app'**
  String get shareThisApp;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get license;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @contribute.
  ///
  /// In en, this message translates to:
  /// **'Contribute'**
  String get contribute;

  /// No description provided for @askGita.
  ///
  /// In en, this message translates to:
  /// **'Ask Gita'**
  String get askGita;

  /// No description provided for @askGitaClear.
  ///
  /// In en, this message translates to:
  /// **'Clear chat'**
  String get askGitaClear;

  /// No description provided for @askGitaHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a question or enter a verse (e.g. 2.47)...'**
  String get askGitaHint;

  /// No description provided for @askGitaTitle.
  ///
  /// In en, this message translates to:
  /// **'Local-First Gita Assistant'**
  String get askGitaTitle;

  /// No description provided for @askGitaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask a question and jump directly to cited shlokas.'**
  String get askGitaSubtitle;

  /// No description provided for @localAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Local AI (Small LLM)'**
  String get localAiTitle;

  /// No description provided for @localAiSubtitleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Optional offline GGUF model'**
  String get localAiSubtitleEmpty;

  /// No description provided for @localAiEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable Local LLM Mode'**
  String get localAiEnable;

  /// No description provided for @localAiDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get localAiDownload;

  /// No description provided for @localAiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'On-device AI responses may vary in accuracy and speed. Always verify with the cited shlokas.'**
  String get localAiDisclaimer;

  /// No description provided for @askGitaStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get askGitaStop;

  /// No description provided for @askGitaSpeak.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get askGitaSpeak;

  /// No description provided for @askGitaStopSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Stop speaking'**
  String get askGitaStopSpeaking;

  /// No description provided for @askGitaCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get askGitaCopy;

  /// No description provided for @askGitaCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get askGitaCopied;

  /// No description provided for @askGitaListening.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get askGitaListening;

  /// No description provided for @askGitaListeningPrompt.
  ///
  /// In en, this message translates to:
  /// **'Listening... speak now'**
  String get askGitaListeningPrompt;

  /// No description provided for @askGitaSpeakQuestion.
  ///
  /// In en, this message translates to:
  /// **'Speak question'**
  String get askGitaSpeakQuestion;

  /// No description provided for @askGitaStopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get askGitaStopListening;

  /// No description provided for @askGitaMicDenied.
  ///
  /// In en, this message translates to:
  /// **'Please allow microphone permission to use voice input'**
  String get askGitaMicDenied;

  /// No description provided for @askGitaRetrievedShlokas.
  ///
  /// In en, this message translates to:
  /// **'Retrieved Shlokas'**
  String get askGitaRetrievedShlokas;

  /// No description provided for @askGitaSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching 701 shlokas...'**
  String get askGitaSearching;

  /// No description provided for @askGitaCached.
  ///
  /// In en, this message translates to:
  /// **'Cached • instant'**
  String get askGitaCached;

  /// No description provided for @askGitaManageModels.
  ///
  /// In en, this message translates to:
  /// **'Manage & Download Models'**
  String get askGitaManageModels;

  /// No description provided for @voiceSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice & Speech Settings'**
  String get voiceSettingsTitle;

  /// No description provided for @voiceMicReady.
  ///
  /// In en, this message translates to:
  /// **'Mic Ready'**
  String get voiceMicReady;

  /// No description provided for @voiceGrantMic.
  ///
  /// In en, this message translates to:
  /// **'Grant Mic'**
  String get voiceGrantMic;

  /// No description provided for @voiceOutputLabel.
  ///
  /// In en, this message translates to:
  /// **'Voice Output (TTS)'**
  String get voiceOutputLabel;

  /// No description provided for @voiceSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get voiceSystemDefault;

  /// No description provided for @voiceTest.
  ///
  /// In en, this message translates to:
  /// **'Test voice'**
  String get voiceTest;

  /// No description provided for @askGitaThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking with {engine}...'**
  String askGitaThinking(String engine);

  /// No description provided for @askGitaStreaming.
  ///
  /// In en, this message translates to:
  /// **'Streaming from {engine}...'**
  String askGitaStreaming(String engine);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
