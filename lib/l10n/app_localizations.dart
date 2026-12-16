import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Book Distribution'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'ISKCON Temple Sankirtan Seva'**
  String get appSubtitle;

  /// Devotional greeting with devotee name
  ///
  /// In en, this message translates to:
  /// **'Hare Krishna 🙏, {name}'**
  String greeting(String name);

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Serving Srila Prabhupada\'s Books'**
  String get splashTagline;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Sankirtan'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your mobile number to record book distribution.'**
  String get loginSubtitle;

  /// No description provided for @phoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get phoneNumberLabel;

  /// No description provided for @phoneNumberHint.
  ///
  /// In en, this message translates to:
  /// **'98765 43210'**
  String get phoneNumberHint;

  /// No description provided for @sendOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtpButton;

  /// No description provided for @verifyOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtpButton;

  /// No description provided for @otpPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit OTP sent to {phone}'**
  String otpPrompt(String phone);

  /// No description provided for @resendOtpIn.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP in {seconds}s'**
  String resendOtpIn(int seconds);

  /// No description provided for @resendOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtpButton;

  /// No description provided for @changePhoneButton.
  ///
  /// In en, this message translates to:
  /// **'Change mobile number'**
  String get changePhoneButton;

  /// No description provided for @authErrorInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 10-digit mobile number.'**
  String get authErrorInvalidPhone;

  /// No description provided for @authErrorInvalidOtp.
  ///
  /// In en, this message translates to:
  /// **'The 6-digit OTP does not match. Please try again.'**
  String get authErrorInvalidOtp;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a little and try again.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network and try again.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'OTP expired. Please request a new OTP.'**
  String get authErrorSessionExpired;

  /// No description provided for @authErrorFirebaseSetup.
  ///
  /// In en, this message translates to:
  /// **'Firebase is not configured yet. Run flutterfire configure to enable phone sign-in.'**
  String get authErrorFirebaseSetup;

  /// No description provided for @authErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in right now. Please try again.'**
  String get authErrorUnknown;

  /// No description provided for @profileSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Profile'**
  String get profileSetupTitle;

  /// No description provided for @profileSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us your name and connect with your temple centre.'**
  String get profileSetupSubtitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get fullNameHint;

  /// No description provided for @photoOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Add Photo (Optional)'**
  String get photoOptionalLabel;

  /// No description provided for @changePhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Change Photo'**
  String get changePhotoLabel;

  /// No description provided for @joinCentreOption.
  ///
  /// In en, this message translates to:
  /// **'Join an existing centre'**
  String get joinCentreOption;

  /// No description provided for @createCentreOption.
  ///
  /// In en, this message translates to:
  /// **'Create a new centre'**
  String get createCentreOption;

  /// No description provided for @centreCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Centre Code (6 characters)'**
  String get centreCodeLabel;

  /// No description provided for @centreCodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. HARE12'**
  String get centreCodeHint;

  /// No description provided for @centreNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Centre Name'**
  String get centreNameLabel;

  /// No description provided for @centreNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter temple or centre name'**
  String get centreNameHint;

  /// No description provided for @completeSetupButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get completeSetupButton;

  /// No description provided for @errorNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get errorNameRequired;

  /// No description provided for @errorCentreCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 6-character centre code.'**
  String get errorCentreCodeInvalid;

  /// No description provided for @errorCentreNotFound.
  ///
  /// In en, this message translates to:
  /// **'No centre found with this code. Please check and try again.'**
  String get errorCentreNotFound;

  /// No description provided for @errorCentreNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a centre name.'**
  String get errorCentreNameRequired;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sankirtan Home'**
  String get homeTitle;

  /// No description provided for @homeReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Foundation Ready'**
  String get homeReadyTitle;

  /// No description provided for @homeReadySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme, Hindi/English localization, book counting rules, and navigation are configured.'**
  String get homeReadySubtitle;

  /// No description provided for @roleHomePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {role}. Your screens will appear here.'**
  String roleHomePlaceholder(String role);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSectionTitle;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी (Hindi)'**
  String get languageHindi;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @editProfileSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get editProfileSectionTitle;

  /// No description provided for @saveProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Save Profile'**
  String get saveProfileButton;

  /// No description provided for @profileSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Profile updated.'**
  String get profileSavedMessage;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logoutButton;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Out?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need to verify your mobile number again to sign back in.'**
  String get logoutConfirmMessage;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get retryButton;

  /// No description provided for @loadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loadingMessage;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyTitle;

  /// No description provided for @roleDevotee.
  ///
  /// In en, this message translates to:
  /// **'Devotee'**
  String get roleDevotee;

  /// No description provided for @roleTeamLeader.
  ///
  /// In en, this message translates to:
  /// **'Team Leader'**
  String get roleTeamLeader;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @loadCatalogButton.
  ///
  /// In en, this message translates to:
  /// **'Load catalog'**
  String get loadCatalogButton;

  /// No description provided for @catalogLoadedMessage.
  ///
  /// In en, this message translates to:
  /// **'Book catalog loaded ({count} titles).'**
  String catalogLoadedMessage(int count);

  /// No description provided for @loadDemoDataButton.
  ///
  /// In en, this message translates to:
  /// **'Load DEMO data'**
  String get loadDemoDataButton;

  /// No description provided for @demoDataLoadedMessage.
  ///
  /// In en, this message translates to:
  /// **'DEMO data loaded.'**
  String get demoDataLoadedMessage;

  /// No description provided for @stockTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stockTabTitle;

  /// No description provided for @issueReturnTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Issue / Return'**
  String get issueReturnTabTitle;

  /// No description provided for @teamIssuesTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Team Issues'**
  String get teamIssuesTabTitle;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @categoryMahaBig.
  ///
  /// In en, this message translates to:
  /// **'Maha Big'**
  String get categoryMahaBig;

  /// No description provided for @categoryBig.
  ///
  /// In en, this message translates to:
  /// **'Big'**
  String get categoryBig;

  /// No description provided for @categoryMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get categoryMedium;

  /// No description provided for @categorySmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get categorySmall;

  /// No description provided for @languageAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get languageAll;

  /// No description provided for @languageHiShort.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get languageHiShort;

  /// No description provided for @languageEnShort.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnShort;

  /// No description provided for @searchBooksHint.
  ///
  /// In en, this message translates to:
  /// **'Search books...'**
  String get searchBooksHint;

  /// No description provided for @searchDevoteeHint.
  ///
  /// In en, this message translates to:
  /// **'Search devotee...'**
  String get searchDevoteeHint;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @issuedLabel.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get issuedLabel;

  /// No description provided for @availableLabel.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get availableLabel;

  /// No description provided for @lowBadge.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get lowBadge;

  /// No description provided for @stockAayaButton.
  ///
  /// In en, this message translates to:
  /// **'Stock aaya'**
  String get stockAayaButton;

  /// No description provided for @adjustStockButton.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get adjustStockButton;

  /// No description provided for @receiveStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Receive Stock (Stock aaya)'**
  String get receiveStockTitle;

  /// No description provided for @adjustStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust Stock'**
  String get adjustStockTitle;

  /// No description provided for @selectBookLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Book'**
  String get selectBookLabel;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// No description provided for @noteOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptionalLabel;

  /// No description provided for @reasonRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (required)'**
  String get reasonRequiredLabel;

  /// No description provided for @errorReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a reason for adjustment.'**
  String get errorReasonRequired;

  /// No description provided for @errorQuantityPositive.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than 0.'**
  String get errorQuantityPositive;

  /// No description provided for @errorInsufficientStock.
  ///
  /// In en, this message translates to:
  /// **'Not enough available stock.'**
  String get errorInsufficientStock;

  /// No description provided for @confirmActionTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Action'**
  String get confirmActionTitle;

  /// No description provided for @confirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmButton;

  /// No description provided for @stockReceivedMessage.
  ///
  /// In en, this message translates to:
  /// **'Stock received'**
  String get stockReceivedMessage;

  /// No description provided for @stockAdjustedMessage.
  ///
  /// In en, this message translates to:
  /// **'Stock adjusted'**
  String get stockAdjustedMessage;

  /// No description provided for @undoButton.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoButton;

  /// No description provided for @stockUndoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Last stock receive undone'**
  String get stockUndoneMessage;

  /// No description provided for @movementHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Movement History'**
  String get movementHistoryTitle;

  /// No description provided for @noMovementsMessage.
  ///
  /// In en, this message translates to:
  /// **'No stock movements recorded yet.'**
  String get noMovementsMessage;

  /// No description provided for @noBooksFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'No books match your filters. Ask an admin to load the catalog.'**
  String get noBooksFoundMessage;

  /// No description provided for @issueBooksLabel.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get issueBooksLabel;

  /// No description provided for @returnBooksLabel.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get returnBooksLabel;

  /// No description provided for @selectDevoteeLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Devotee'**
  String get selectDevoteeLabel;

  /// No description provided for @addBooksLabel.
  ///
  /// In en, this message translates to:
  /// **'Add Books'**
  String get addBooksLabel;

  /// No description provided for @reviewAndConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Review & Confirm'**
  String get reviewAndConfirmButton;

  /// No description provided for @issueSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Books issued successfully'**
  String get issueSuccessMessage;

  /// No description provided for @returnSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Return & sale recorded'**
  String get returnSuccessMessage;

  /// No description provided for @noOpenIssuesMessage.
  ///
  /// In en, this message translates to:
  /// **'No open issues for this devotee.'**
  String get noOpenIssuesMessage;

  /// No description provided for @returnedLabel.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get returnedLabel;

  /// No description provided for @soldLabel.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get soldLabel;

  /// No description provided for @remainingDiffLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {diff}'**
  String remainingDiffLabel(int diff);

  /// No description provided for @matchedLabel.
  ///
  /// In en, this message translates to:
  /// **'Matched'**
  String get matchedLabel;

  /// No description provided for @hisaabMismatchWarning.
  ///
  /// In en, this message translates to:
  /// **'Hisaab mismatch: {sold} sold vs {logged} logged entries.'**
  String hisaabMismatchWarning(int sold, int logged);

  /// No description provided for @noTeamIssuesMessage.
  ///
  /// In en, this message translates to:
  /// **'No open issues in your team.'**
  String get noTeamIssuesMessage;

  /// No description provided for @movementTypeReceive.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get movementTypeReceive;

  /// No description provided for @movementTypeIssue.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get movementTypeIssue;

  /// No description provided for @movementTypeReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get movementTypeReturn;

  /// No description provided for @movementTypeAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get movementTypeAdjust;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @thisWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeekLabel;

  /// No description provided for @marathonTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Marathon Total'**
  String get marathonTotalLabel;

  /// No description provided for @dailyTargetProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} / {target} books'**
  String dailyTargetProgress(int done, int target);

  /// No description provided for @myBooksTitle.
  ///
  /// In en, this message translates to:
  /// **'My Books'**
  String get myBooksTitle;

  /// No description provided for @issuedToMeLabel.
  ///
  /// In en, this message translates to:
  /// **'Issued to me'**
  String get issuedToMeLabel;

  /// No description provided for @soldByMeLabel.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get soldByMeLabel;

  /// No description provided for @balanceWithMeLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance with me'**
  String get balanceWithMeLabel;

  /// No description provided for @rankChipLabel.
  ///
  /// In en, this message translates to:
  /// **'Your rank today: {rank}'**
  String rankChipLabel(int rank);

  /// No description provided for @rankUnrankedLabel.
  ///
  /// In en, this message translates to:
  /// **'Your rank today: —'**
  String get rankUnrankedLabel;

  /// No description provided for @addEntryFab.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get addEntryFab;

  /// No description provided for @myEntriesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Entries'**
  String get myEntriesTitle;

  /// No description provided for @chooseCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Category'**
  String get chooseCategoryTitle;

  /// No description provided for @chooseBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Book'**
  String get chooseBookTitle;

  /// No description provided for @enterQtyLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Quantity & Location'**
  String get enterQtyLocationTitle;

  /// No description provided for @locationOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Location (optional)'**
  String get locationOptionalLabel;

  /// No description provided for @locationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Gate, Market, Metro'**
  String get locationHint;

  /// No description provided for @addToListButton.
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get addToListButton;

  /// No description provided for @saveAllButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Save ({count})'**
  String saveAllButton(int count);

  /// No description provided for @cartItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Books to save'**
  String get cartItemsTitle;

  /// No description provided for @countsAsBooks.
  ///
  /// In en, this message translates to:
  /// **'Counts as {count} books'**
  String countsAsBooks(int count);

  /// No description provided for @countsAsOneBook.
  ///
  /// In en, this message translates to:
  /// **'Counts as 1 book'**
  String get countsAsOneBook;

  /// No description provided for @thankYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Hare Krishna 🙏'**
  String get thankYouTitle;

  /// No description provided for @thankYouSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your seva has been recorded.'**
  String get thankYouSubtitle;

  /// No description provided for @syncPendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Sync pending'**
  String get syncPendingLabel;

  /// No description provided for @editEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Entry'**
  String get editEntryTitle;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Entry?'**
  String get deleteEntryTitle;

  /// No description provided for @deleteEntryMessage.
  ///
  /// In en, this message translates to:
  /// **'This will remove the entry and update today\'s count.'**
  String get deleteEntryMessage;

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// No description provided for @editButton.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editButton;

  /// No description provided for @rejectedBadge.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejectedBadge;

  /// No description provided for @rejectedReasonPrefix.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String rejectedReasonPrefix(String reason);

  /// No description provided for @noEntriesMessage.
  ///
  /// In en, this message translates to:
  /// **'No entries recorded yet.'**
  String get noEntriesMessage;

  /// No description provided for @leaderboardComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Live leaderboard will appear here.'**
  String get leaderboardComingSoon;

  /// No description provided for @leaderboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboardTitle;

  /// No description provided for @periodToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get periodToday;

  /// No description provided for @periodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get periodThisWeek;

  /// No description provided for @periodMarathon.
  ///
  /// In en, this message translates to:
  /// **'Marathon'**
  String get periodMarathon;

  /// No description provided for @scopeDevotees.
  ///
  /// In en, this message translates to:
  /// **'Devotees'**
  String get scopeDevotees;

  /// No description provided for @scopeTeams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get scopeTeams;

  /// No description provided for @noActiveMarathonMessage.
  ///
  /// In en, this message translates to:
  /// **'No active marathon right now.'**
  String get noActiveMarathonMessage;

  /// No description provided for @allDevoteesHeader.
  ///
  /// In en, this message translates to:
  /// **'All Devotees ({count})'**
  String allDevoteesHeader(int count);

  /// No description provided for @allTeamsHeader.
  ///
  /// In en, this message translates to:
  /// **'All Teams ({count})'**
  String allTeamsHeader(int count);

  /// No description provided for @myRankLabel.
  ///
  /// In en, this message translates to:
  /// **'My Rank'**
  String get myRankLabel;

  /// No description provided for @sevaPricelessFooter.
  ///
  /// In en, this message translates to:
  /// **'Every devotee\'s seva is priceless.'**
  String get sevaPricelessFooter;

  /// No description provided for @noTeamsConfiguredMessage.
  ///
  /// In en, this message translates to:
  /// **'No teams configured yet.'**
  String get noTeamsConfiguredMessage;

  /// No description provided for @breakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Book Breakdown'**
  String get breakdownTitle;

  /// No description provided for @sbShortLabel.
  ///
  /// In en, this message translates to:
  /// **'SB'**
  String get sbShortLabel;

  /// No description provided for @kbShortLabel.
  ///
  /// In en, this message translates to:
  /// **'KB'**
  String get kbShortLabel;

  /// No description provided for @bgShortLabel.
  ///
  /// In en, this message translates to:
  /// **'BG'**
  String get bgShortLabel;

  /// No description provided for @reportsTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTabTitle;

  /// No description provided for @reportDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Report Date'**
  String get reportDateLabel;

  /// No description provided for @dailyCategoryReportButton.
  ///
  /// In en, this message translates to:
  /// **'Daily Category Report'**
  String get dailyCategoryReportButton;

  /// No description provided for @devoteeWiseReportButton.
  ///
  /// In en, this message translates to:
  /// **'Devotee-wise Report'**
  String get devoteeWiseReportButton;

  /// No description provided for @reportPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Report Preview'**
  String get reportPreviewTitle;

  /// No description provided for @copyButton.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyButton;

  /// No description provided for @copiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedMessage;

  /// No description provided for @shareWhatsAppButton.
  ///
  /// In en, this message translates to:
  /// **'Share on WhatsApp'**
  String get shareWhatsAppButton;

  /// No description provided for @monthlySummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Summary'**
  String get monthlySummaryTitle;

  /// No description provided for @openLeaderboardButton.
  ///
  /// In en, this message translates to:
  /// **'Open Leaderboard'**
  String get openLeaderboardButton;

  /// No description provided for @csvExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get csvExportTitle;

  /// No description provided for @shareCsvButton.
  ///
  /// In en, this message translates to:
  /// **'Share as CSV'**
  String get shareCsvButton;

  /// No description provided for @dateRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String dateRangeLabel(String start, String end);

  /// No description provided for @devoteesTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Devotees'**
  String get devoteesTabTitle;

  /// No description provided for @createTodaysReportButton.
  ///
  /// In en, this message translates to:
  /// **'Aaj ki report banao'**
  String get createTodaysReportButton;

  /// No description provided for @activeDevoteesCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Devotees'**
  String get activeDevoteesCountLabel;

  /// No description provided for @top3Title.
  ///
  /// In en, this message translates to:
  /// **'Top 3 Today'**
  String get top3Title;

  /// No description provided for @alertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alertsTitle;

  /// No description provided for @noAlertsMessage.
  ///
  /// In en, this message translates to:
  /// **'No alerts right now.'**
  String get noAlertsMessage;

  /// No description provided for @lowStockAlert.
  ///
  /// In en, this message translates to:
  /// **'Low stock: {book} ({available} left)'**
  String lowStockAlert(String book, int available);

  /// No description provided for @largeEntryAlert.
  ///
  /// In en, this message translates to:
  /// **'Large entry: {name} logged {books} books'**
  String largeEntryAlert(String name, int books);

  /// No description provided for @openIssueAlert.
  ///
  /// In en, this message translates to:
  /// **'Open issue: {name} ({qty} pending)'**
  String openIssueAlert(String name, int qty);

  /// No description provided for @inviteDevoteesTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite Devotees'**
  String get inviteDevoteesTitle;

  /// No description provided for @shareInviteButton.
  ///
  /// In en, this message translates to:
  /// **'Share Invite'**
  String get shareInviteButton;

  /// No description provided for @inviteMessageTemplate.
  ///
  /// In en, this message translates to:
  /// **'Join {appName} with code {code}'**
  String inviteMessageTemplate(String appName, String code);

  /// No description provided for @activeBadge.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeBadge;

  /// No description provided for @inactiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactiveBadge;

  /// No description provided for @teamsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get teamsSectionTitle;

  /// No description provided for @createTeamButton.
  ///
  /// In en, this message translates to:
  /// **'Create Team'**
  String get createTeamButton;

  /// No description provided for @teamNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Team Name'**
  String get teamNameLabel;

  /// No description provided for @assignTeamLabel.
  ///
  /// In en, this message translates to:
  /// **'Assign Team'**
  String get assignTeamLabel;

  /// No description provided for @noTeamLabel.
  ///
  /// In en, this message translates to:
  /// **'No Team'**
  String get noTeamLabel;

  /// No description provided for @personalTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Personal Daily Target'**
  String get personalTargetLabel;

  /// No description provided for @changeRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get changeRoleLabel;

  /// No description provided for @deactivateButton.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivateButton;

  /// No description provided for @reactivateButton.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get reactivateButton;

  /// No description provided for @lastAdminError.
  ///
  /// In en, this message translates to:
  /// **'At least one active admin is required.'**
  String get lastAdminError;

  /// No description provided for @allTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'All-Time'**
  String get allTimeLabel;

  /// No description provided for @entryReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Entry Review'**
  String get entryReviewTitle;

  /// No description provided for @rejectButton.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectButton;

  /// No description provided for @rejectReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Rejection Reason'**
  String get rejectReasonLabel;

  /// No description provided for @editedByAdminBadge.
  ///
  /// In en, this message translates to:
  /// **'Edited by admin'**
  String get editedByAdminBadge;

  /// No description provided for @adminSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Centre Settings'**
  String get adminSettingsTitle;

  /// No description provided for @defaultDailyTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Default Daily Target'**
  String get defaultDailyTargetLabel;

  /// No description provided for @lowStockDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Low-stock Threshold'**
  String get lowStockDefaultLabel;

  /// No description provided for @largeEntryThresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'Large-entry Alert Threshold'**
  String get largeEntryThresholdLabel;

  /// No description provided for @saveSettingsButton.
  ///
  /// In en, this message translates to:
  /// **'Save Settings'**
  String get saveSettingsButton;

  /// No description provided for @settingsSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Settings saved.'**
  String get settingsSavedMessage;

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inboxTitle;

  /// No description provided for @noAnnouncementsMessage.
  ///
  /// In en, this message translates to:
  /// **'No announcements yet.'**
  String get noAnnouncementsMessage;

  /// No description provided for @newAnnouncementTitle.
  ///
  /// In en, this message translates to:
  /// **'New Announcement'**
  String get newAnnouncementTitle;

  /// No description provided for @announcementTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get announcementTitleLabel;

  /// No description provided for @announcementMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get announcementMessageLabel;

  /// No description provided for @audienceAll.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get audienceAll;

  /// No description provided for @audienceTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get audienceTeam;

  /// No description provided for @audienceSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected Devotees'**
  String get audienceSelected;

  /// No description provided for @sendAnnouncementButton.
  ///
  /// In en, this message translates to:
  /// **'Send Announcement'**
  String get sendAnnouncementButton;

  /// No description provided for @announcementSentMessage.
  ///
  /// In en, this message translates to:
  /// **'Announcement sent'**
  String get announcementSentMessage;

  /// No description provided for @eveningReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Evening devotee reminder (8 PM)'**
  String get eveningReminderLabel;

  /// No description provided for @morningReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Morning admin report reminder (8 AM)'**
  String get morningReminderLabel;

  /// No description provided for @marathonTitle.
  ///
  /// In en, this message translates to:
  /// **'Marathon'**
  String get marathonTitle;

  /// No description provided for @createMarathonButton.
  ///
  /// In en, this message translates to:
  /// **'Create Marathon'**
  String get createMarathonButton;

  /// No description provided for @marathonNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Marathon Name'**
  String get marathonNameLabel;

  /// No description provided for @centreTargetOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Centre Target (optional)'**
  String get centreTargetOptionalLabel;

  /// No description provided for @perDevoteeTargetOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Per-devotee Target (optional)'**
  String get perDevoteeTargetOptionalLabel;

  /// No description provided for @daysRemainingLabel.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String daysRemainingLabel(int days);

  /// No description provided for @marathonCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Marathon Complete'**
  String get marathonCompleteTitle;

  /// No description provided for @shareSummaryButton.
  ///
  /// In en, this message translates to:
  /// **'Share Summary'**
  String get shareSummaryButton;

  /// No description provided for @completeMarathonButton.
  ///
  /// In en, this message translates to:
  /// **'End Marathon'**
  String get completeMarathonButton;

  /// No description provided for @milestonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get milestonesTitle;

  /// No description provided for @errorInternetRequired.
  ///
  /// In en, this message translates to:
  /// **'Internet required. Please connect to the network and try again.'**
  String get errorInternetRequired;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission for this action.'**
  String get errorPermissionDenied;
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
    'that was used.',
  );
}
