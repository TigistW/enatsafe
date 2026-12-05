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
  /// **'አማርኛ'**
  String get langAmharic;

  /// No description provided for @langOromo.
  ///
  /// In en, this message translates to:
  /// **'Afaan Oromoo'**
  String get langOromo;

  /// No description provided for @langTigrinya.
  ///
  /// In en, this message translates to:
  /// **'ትግርኛ'**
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
  /// **'991'**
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

  /// No description provided for @helpWithMath.
  ///
  /// In en, this message translates to:
  /// **'Help with math?'**
  String get helpWithMath;

  /// No description provided for @coreFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Core Resources & Support'**
  String get coreFeaturesTitle;

  /// No description provided for @coreFeaturesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore confidential guides, nearby care & AI help'**
  String get coreFeaturesSubtitle;

  /// No description provided for @rightsPrevention.
  ///
  /// In en, this message translates to:
  /// **'Rights & prevention'**
  String get rightsPrevention;

  /// No description provided for @clinicsShelters.
  ///
  /// In en, this message translates to:
  /// **'Clinics & shelters'**
  String get clinicsShelters;

  /// No description provided for @aiCompanion.
  ///
  /// In en, this message translates to:
  /// **'24/7 AI companion'**
  String get aiCompanion;

  /// No description provided for @protectionPlans.
  ///
  /// In en, this message translates to:
  /// **'Protection plans'**
  String get protectionPlans;

  /// No description provided for @sosBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Instant 1-tap live broadcast & GPS alert'**
  String get sosBannerSubtitle;

  /// No description provided for @checkReferralStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Check My Referral Status'**
  String get checkReferralStatusTitle;

  /// No description provided for @checkReferralStatusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your reference code (e.g. K7M-4XQ). Only the status is returned.'**
  String get checkReferralStatusSubtitle;

  /// No description provided for @checkButton.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get checkButton;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status:'**
  String get statusLabel;

  /// No description provided for @changePinsTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Real & Duress PINs'**
  String get changePinsTitle;

  /// No description provided for @changePinsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-locks after 1 min idle · Shake to exit'**
  String get changePinsSubtitle;

  /// No description provided for @providerPortalTitle.
  ///
  /// In en, this message translates to:
  /// **'Provider Portal (Clinics & Legal)'**
  String get providerPortalTitle;

  /// No description provided for @providerPortalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View consented referrals & manage cases'**
  String get providerPortalSubtitle;

  /// No description provided for @dispatcherTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency Dispatch Center'**
  String get dispatcherTitle;

  /// No description provided for @dispatcherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Live SOS alerts, GPS maps & responder dispatch'**
  String get dispatcherSubtitle;

  /// No description provided for @deleteEverythingTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Everything & Exit'**
  String get deleteEverythingTitle;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete everything?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will wipe your encrypted vault, cached services, and custom PINs, and return to the calculator.'**
  String get deleteConfirmBody;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @updatePinsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Calculator PINs'**
  String get updatePinsDialogTitle;

  /// No description provided for @pinDefaultsHint.
  ///
  /// In en, this message translates to:
  /// **'Demo defaults: Real PIN 1999 · Duress PIN 0000'**
  String get pinDefaultsHint;

  /// No description provided for @newRealPinLabel.
  ///
  /// In en, this message translates to:
  /// **'New Real PIN (digits)'**
  String get newRealPinLabel;

  /// No description provided for @newDuressPinLabel.
  ///
  /// In en, this message translates to:
  /// **'New Duress PIN (digits)'**
  String get newDuressPinLabel;

  /// No description provided for @selectLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language / ቋንቋ'**
  String get selectLanguageTitle;

  /// No description provided for @fictionalDemoNotice.
  ///
  /// In en, this message translates to:
  /// **'Fictional demo service (not verified)'**
  String get fictionalDemoNotice;

  /// No description provided for @openNavigation.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get openNavigation;

  /// No description provided for @recommendedServicesHeading.
  ///
  /// In en, this message translates to:
  /// **'Recommended nearby services (fictional demo)'**
  String get recommendedServicesHeading;

  /// No description provided for @mythsAndFactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Myths vs. Facts'**
  String get mythsAndFactsTitle;

  /// No description provided for @keyPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Key Things to Know'**
  String get keyPointsTitle;

  /// No description provided for @findServicesForTopic.
  ///
  /// In en, this message translates to:
  /// **'Find Support Services'**
  String get findServicesForTopic;

  /// No description provided for @staffPortalTitle.
  ///
  /// In en, this message translates to:
  /// **'EnatSafe Staff Portal'**
  String get staffPortalTitle;

  /// No description provided for @staffPortalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Secure provider & emergency response access'**
  String get staffPortalSubtitle;

  /// No description provided for @staffSignIn.
  ///
  /// In en, this message translates to:
  /// **'Provider & Dispatch Sign-In'**
  String get staffSignIn;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Staff Username'**
  String get usernameLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInButton;

  /// No description provided for @signOutButton.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutButton;

  /// No description provided for @quickPresets.
  ///
  /// In en, this message translates to:
  /// **'Quick Demo Presets'**
  String get quickPresets;

  /// No description provided for @tapPresetHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any role below to pre-fill credentials:'**
  String get tapPresetHint;

  /// No description provided for @referralsTab.
  ///
  /// In en, this message translates to:
  /// **'Service Referrals'**
  String get referralsTab;

  /// No description provided for @dispatchTab.
  ///
  /// In en, this message translates to:
  /// **'Emergency Dispatch'**
  String get dispatchTab;

  /// No description provided for @liveSosFeed.
  ///
  /// In en, this message translates to:
  /// **'Live Emergency SOS Feed'**
  String get liveSosFeed;

  /// No description provided for @callSurvivor.
  ///
  /// In en, this message translates to:
  /// **'Call Survivor'**
  String get callSurvivor;

  /// No description provided for @callContact.
  ///
  /// In en, this message translates to:
  /// **'Call Contact'**
  String get callContact;

  /// No description provided for @noReferralsMessage.
  ///
  /// In en, this message translates to:
  /// **'No referrals found under this filter'**
  String get noReferralsMessage;

  /// No description provided for @noAlertsMessage.
  ///
  /// In en, this message translates to:
  /// **'No active emergency alerts at this time.'**
  String get noAlertsMessage;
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
