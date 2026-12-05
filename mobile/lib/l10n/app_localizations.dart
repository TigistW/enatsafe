import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';
import 'app_localizations_om.dart';
import 'app_localizations_ti.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
    Locale('om'),
    Locale('ti')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'EnatSafe'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Learn · Get Help · Stay Safe'**
  String get tagline;

  /// No description provided for @subtitleEthiopia.
  ///
  /// In en, this message translates to:
  /// **'A safer Ethiopia\nfor every woman and girl'**
  String get subtitleEthiopia;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @langAmharic.
  ///
  /// In en, this message translates to:
  /// **'Amharic'**
  String get langAmharic;

  /// No description provided for @langOromo.
  ///
  /// In en, this message translates to:
  /// **'Oromo'**
  String get langOromo;

  /// No description provided for @langTigrinya.
  ///
  /// In en, this message translates to:
  /// **'Tigrinya'**
  String get langTigrinya;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @quickExit.
  ///
  /// In en, this message translates to:
  /// **'Quick exit'**
  String get quickExit;

  /// No description provided for @quickExitUpper.
  ///
  /// In en, this message translates to:
  /// **'Quick Exit'**
  String get quickExitUpper;

  /// No description provided for @greetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Selam, Sister!'**
  String get greetingTitle;

  /// No description provided for @greetingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You are not alone. We are here to support you.'**
  String get greetingSubtitle;

  /// No description provided for @needHelpNow.
  ///
  /// In en, this message translates to:
  /// **'Need Help Now?'**
  String get needHelpNow;

  /// No description provided for @needHelpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get immediate support or report safely'**
  String get needHelpSubtitle;

  /// No description provided for @tileLearnTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn about GBV and your rights'**
  String get tileLearnTitle;

  /// No description provided for @tileServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Find Support Services'**
  String get tileServicesTitle;

  /// No description provided for @tileChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk to EnatBot (AI Assistant)'**
  String get tileChatTitle;

  /// No description provided for @tileSafetyTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety Tips'**
  String get tileSafetyTipsTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get navServices;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get navLearn;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @enatBotTitle.
  ///
  /// In en, this message translates to:
  /// **'EnatBot'**
  String get enatBotTitle;

  /// No description provided for @enatBotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your AI Safety Assistant'**
  String get enatBotSubtitle;

  /// No description provided for @enatBotWelcome.
  ///
  /// In en, this message translates to:
  /// **'Hello! I am EnatBot. How can I help you today?'**
  String get enatBotWelcome;

  /// No description provided for @enatBotDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Answers come from verified guides. I cannot make legal or medical decisions.'**
  String get enatBotDisclaimer;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessage;

  /// No description provided for @emergencySosTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency SOS'**
  String get emergencySosTitle;

  /// No description provided for @emergencySosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You are in danger or need immediate help?'**
  String get emergencySosSubtitle;

  /// No description provided for @sendAlert.
  ///
  /// In en, this message translates to:
  /// **'Send Alert'**
  String get sendAlert;

  /// No description provided for @holdToSend.
  ///
  /// In en, this message translates to:
  /// **'Hold 2s to Send'**
  String get holdToSend;

  /// No description provided for @orCall.
  ///
  /// In en, this message translates to:
  /// **'Or call:'**
  String get orCall;

  /// No description provided for @emergencyNumberPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'[EMERGENCY NUMBER]'**
  String get emergencyNumberPlaceholder;

  /// No description provided for @locationSharedNote.
  ///
  /// In en, this message translates to:
  /// **'Your location is shared only with trusted contacts.'**
  String get locationSharedNote;

  /// No description provided for @supportServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Support Services'**
  String get supportServicesTitle;

  /// No description provided for @searchServicesHint.
  ///
  /// In en, this message translates to:
  /// **'Search nearby services...'**
  String get searchServicesHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterHealthcare.
  ///
  /// In en, this message translates to:
  /// **'Healthcare'**
  String get filterHealthcare;

  /// No description provided for @filterLegalAid.
  ///
  /// In en, this message translates to:
  /// **'Legal Aid'**
  String get filterLegalAid;

  /// No description provided for @filterShelter.
  ///
  /// In en, this message translates to:
  /// **'Shelter'**
  String get filterShelter;

  /// No description provided for @filterCounseling.
  ///
  /// In en, this message translates to:
  /// **'Counseling'**
  String get filterCounseling;

  /// No description provided for @fictionalBadge.
  ///
  /// In en, this message translates to:
  /// **'Fictional'**
  String get fictionalBadge;

  /// No description provided for @callButton.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callButton;

  /// No description provided for @getReferralButton.
  ///
  /// In en, this message translates to:
  /// **'Get Referral'**
  String get getReferralButton;

  /// No description provided for @reportGbvTitle.
  ///
  /// In en, this message translates to:
  /// **'Report GBV'**
  String get reportGbvTitle;

  /// No description provided for @stepAboutYou.
  ///
  /// In en, this message translates to:
  /// **'About You'**
  String get stepAboutYou;

  /// No description provided for @stepSituation.
  ///
  /// In en, this message translates to:
  /// **'Situation'**
  String get stepSituation;

  /// No description provided for @stepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get stepReview;

  /// No description provided for @tellUsWhatHappened.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened'**
  String get tellUsWhatHappened;

  /// No description provided for @optionalLabel.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get optionalLabel;

  /// No description provided for @describeOwnWords.
  ///
  /// In en, this message translates to:
  /// **'You can describe what happened in your own words...'**
  String get describeOwnWords;

  /// No description provided for @speakButton.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get speakButton;

  /// No description provided for @chooseSupportNeed.
  ///
  /// In en, this message translates to:
  /// **'Choose the support you need'**
  String get chooseSupportNeed;

  /// No description provided for @supportMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical Care'**
  String get supportMedical;

  /// No description provided for @supportLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal Support'**
  String get supportLegal;

  /// No description provided for @supportCounseling.
  ///
  /// In en, this message translates to:
  /// **'Counseling'**
  String get supportCounseling;

  /// No description provided for @supportShelter.
  ///
  /// In en, this message translates to:
  /// **'Safe Shelter'**
  String get supportShelter;

  /// No description provided for @consentNotice.
  ///
  /// In en, this message translates to:
  /// **'Only what you tick and choose to share is sent. You can stop at any time.'**
  String get consentNotice;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @submitReferral.
  ///
  /// In en, this message translates to:
  /// **'Submit Referral'**
  String get submitReferral;

  /// No description provided for @learnPreventTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn & Prevent'**
  String get learnPreventTitle;

  /// No description provided for @recognizeSigns.
  ///
  /// In en, this message translates to:
  /// **'Recognize the Signs'**
  String get recognizeSigns;

  /// No description provided for @recognizeSignsDesc.
  ///
  /// In en, this message translates to:
  /// **'Learn about different forms of GBV and how to prevent it.'**
  String get recognizeSignsDesc;

  /// No description provided for @topicWhatIsGbv.
  ///
  /// In en, this message translates to:
  /// **'What is GBV?'**
  String get topicWhatIsGbv;

  /// No description provided for @topicHealthyRelationships.
  ///
  /// In en, this message translates to:
  /// **'Healthy Relationships'**
  String get topicHealthyRelationships;

  /// No description provided for @topicConsentRights.
  ///
  /// In en, this message translates to:
  /// **'Consent & Your Rights'**
  String get topicConsentRights;

  /// No description provided for @topicSafetyTips.
  ///
  /// In en, this message translates to:
  /// **'Safety Tips'**
  String get topicSafetyTips;

  /// No description provided for @takeQuiz.
  ///
  /// In en, this message translates to:
  /// **'Take a Quiz'**
  String get takeQuiz;

  /// No description provided for @testKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Test your knowledge'**
  String get testKnowledge;

  /// No description provided for @startButton.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startButton;

  /// No description provided for @allSetTitle.
  ///
  /// In en, this message translates to:
  /// **'You are All Set!'**
  String get allSetTitle;

  /// No description provided for @allSetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your support request has been submitted. Remember, you are brave and not alone.'**
  String get allSetSubtitle;

  /// No description provided for @referenceCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'REFERENCE CODE'**
  String get referenceCodeLabel;

  /// No description provided for @memoriseNote.
  ///
  /// In en, this message translates to:
  /// **'Memorise it. It is not saved on this phone.'**
  String get memoriseNote;

  /// No description provided for @returnToHome.
  ///
  /// In en, this message translates to:
  /// **'Return to Home'**
  String get returnToHome;

  /// No description provided for @deleteThisAndExit.
  ///
  /// In en, this message translates to:
  /// **'Delete this and exit'**
  String get deleteThisAndExit;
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
      <String>['am', 'en', 'om', 'ti'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
    case 'om':
      return AppLocalizationsOm();
    case 'ti':
      return AppLocalizationsTi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
