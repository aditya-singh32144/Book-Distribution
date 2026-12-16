// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Book Distribution';

  @override
  String get appSubtitle => 'ISKCON Temple Sankirtan Seva';

  @override
  String greeting(String name) {
    return 'Hare Krishna 🙏, $name';
  }

  @override
  String get splashTagline => 'Serving Srila Prabhupada\'s Books';

  @override
  String get loginTitle => 'Welcome to Sankirtan';

  @override
  String get loginSubtitle =>
      'Sign in with your mobile number to record book distribution.';

  @override
  String get phoneNumberLabel => 'Mobile Number';

  @override
  String get phoneNumberHint => '98765 43210';

  @override
  String get sendOtpButton => 'Send OTP';

  @override
  String get verifyOtpButton => 'Verify OTP';

  @override
  String otpPrompt(String phone) {
    return 'Enter the 6-digit OTP sent to $phone';
  }

  @override
  String resendOtpIn(int seconds) {
    return 'Resend OTP in ${seconds}s';
  }

  @override
  String get resendOtpButton => 'Resend OTP';

  @override
  String get changePhoneButton => 'Change mobile number';

  @override
  String get authErrorInvalidPhone =>
      'Please enter a valid 10-digit mobile number.';

  @override
  String get authErrorInvalidOtp =>
      'The 6-digit OTP does not match. Please try again.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Please wait a little and try again.';

  @override
  String get authErrorNetwork =>
      'No internet connection. Please check your network and try again.';

  @override
  String get authErrorSessionExpired =>
      'OTP expired. Please request a new OTP.';

  @override
  String get authErrorFirebaseSetup =>
      'Firebase is not configured yet. Run flutterfire configure to enable phone sign-in.';

  @override
  String get authErrorUnknown =>
      'Could not sign in right now. Please try again.';

  @override
  String get profileSetupTitle => 'Your Profile';

  @override
  String get profileSetupSubtitle =>
      'Tell us your name and connect with your temple centre.';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get fullNameHint => 'Enter your name';

  @override
  String get photoOptionalLabel => 'Add Photo (Optional)';

  @override
  String get changePhotoLabel => 'Change Photo';

  @override
  String get joinCentreOption => 'Join an existing centre';

  @override
  String get createCentreOption => 'Create a new centre';

  @override
  String get centreCodeLabel => 'Centre Code (6 characters)';

  @override
  String get centreCodeHint => 'e.g. HARE12';

  @override
  String get centreNameLabel => 'Centre Name';

  @override
  String get centreNameHint => 'Enter temple or centre name';

  @override
  String get completeSetupButton => 'Continue';

  @override
  String get errorNameRequired => 'Please enter your full name.';

  @override
  String get errorCentreCodeInvalid =>
      'Please enter a valid 6-character centre code.';

  @override
  String get errorCentreNotFound =>
      'No centre found with this code. Please check and try again.';

  @override
  String get errorCentreNameRequired => 'Please enter a centre name.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get homeTitle => 'Sankirtan Home';

  @override
  String get homeReadyTitle => 'Foundation Ready';

  @override
  String get homeReadySubtitle =>
      'Theme, Hindi/English localization, book counting rules, and navigation are configured.';

  @override
  String roleHomePlaceholder(String role) {
    return 'Signed in as $role. Your screens will appear here.';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageSectionTitle => 'Language';

  @override
  String get languageHindi => 'हिन्दी (Hindi)';

  @override
  String get languageEnglish => 'English';

  @override
  String get editProfileSectionTitle => 'Profile';

  @override
  String get saveProfileButton => 'Save Profile';

  @override
  String get profileSavedMessage => 'Profile updated.';

  @override
  String get logoutButton => 'Log Out';

  @override
  String get logoutConfirmTitle => 'Log Out?';

  @override
  String get logoutConfirmMessage =>
      'You will need to verify your mobile number again to sign back in.';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get retryButton => 'Try Again';

  @override
  String get loadingMessage => 'Loading...';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get roleDevotee => 'Devotee';

  @override
  String get roleTeamLeader => 'Team Leader';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get loadCatalogButton => 'Load catalog';

  @override
  String catalogLoadedMessage(int count) {
    return 'Book catalog loaded ($count titles).';
  }

  @override
  String get loadDemoDataButton => 'Load DEMO data';

  @override
  String get demoDataLoadedMessage => 'DEMO data loaded.';

  @override
  String get stockTabTitle => 'Stock';

  @override
  String get issueReturnTabTitle => 'Issue / Return';

  @override
  String get teamIssuesTabTitle => 'Team Issues';

  @override
  String get allCategories => 'All';

  @override
  String get categoryMahaBig => 'Maha Big';

  @override
  String get categoryBig => 'Big';

  @override
  String get categoryMedium => 'Medium';

  @override
  String get categorySmall => 'Small';

  @override
  String get languageAll => 'All';

  @override
  String get languageHiShort => 'Hindi';

  @override
  String get languageEnShort => 'English';

  @override
  String get searchBooksHint => 'Search books...';

  @override
  String get searchDevoteeHint => 'Search devotee...';

  @override
  String get totalLabel => 'Total';

  @override
  String get issuedLabel => 'Issued';

  @override
  String get availableLabel => 'Available';

  @override
  String get lowBadge => 'Low';

  @override
  String get stockAayaButton => 'Stock aaya';

  @override
  String get adjustStockButton => 'Adjust';

  @override
  String get receiveStockTitle => 'Receive Stock (Stock aaya)';

  @override
  String get adjustStockTitle => 'Adjust Stock';

  @override
  String get selectBookLabel => 'Select Book';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get noteOptionalLabel => 'Note (optional)';

  @override
  String get reasonRequiredLabel => 'Reason (required)';

  @override
  String get errorReasonRequired => 'Please enter a reason for adjustment.';

  @override
  String get errorQuantityPositive => 'Quantity must be greater than 0.';

  @override
  String get errorInsufficientStock => 'Not enough available stock.';

  @override
  String get confirmActionTitle => 'Confirm Action';

  @override
  String get confirmButton => 'Confirm';

  @override
  String get stockReceivedMessage => 'Stock received';

  @override
  String get stockAdjustedMessage => 'Stock adjusted';

  @override
  String get undoButton => 'Undo';

  @override
  String get stockUndoneMessage => 'Last stock receive undone';

  @override
  String get movementHistoryTitle => 'Movement History';

  @override
  String get noMovementsMessage => 'No stock movements recorded yet.';

  @override
  String get noBooksFoundMessage =>
      'No books match your filters. Ask an admin to load the catalog.';

  @override
  String get issueBooksLabel => 'Issue';

  @override
  String get returnBooksLabel => 'Return';

  @override
  String get selectDevoteeLabel => 'Select Devotee';

  @override
  String get addBooksLabel => 'Add Books';

  @override
  String get reviewAndConfirmButton => 'Review & Confirm';

  @override
  String get issueSuccessMessage => 'Books issued successfully';

  @override
  String get returnSuccessMessage => 'Return & sale recorded';

  @override
  String get noOpenIssuesMessage => 'No open issues for this devotee.';

  @override
  String get returnedLabel => 'Returned';

  @override
  String get soldLabel => 'Sold';

  @override
  String remainingDiffLabel(int diff) {
    return 'Remaining: $diff';
  }

  @override
  String get matchedLabel => 'Matched';

  @override
  String hisaabMismatchWarning(int sold, int logged) {
    return 'Hisaab mismatch: $sold sold vs $logged logged entries.';
  }

  @override
  String get noTeamIssuesMessage => 'No open issues in your team.';

  @override
  String get movementTypeReceive => 'Receive';

  @override
  String get movementTypeIssue => 'Issue';

  @override
  String get movementTypeReturn => 'Return';

  @override
  String get movementTypeAdjust => 'Adjust';

  @override
  String get todayLabel => 'Today';

  @override
  String get thisWeekLabel => 'This Week';

  @override
  String get marathonTotalLabel => 'Marathon Total';

  @override
  String dailyTargetProgress(int done, int target) {
    return '$done / $target books';
  }

  @override
  String get myBooksTitle => 'My Books';

  @override
  String get issuedToMeLabel => 'Issued to me';

  @override
  String get soldByMeLabel => 'Sold';

  @override
  String get balanceWithMeLabel => 'Balance with me';

  @override
  String rankChipLabel(int rank) {
    return 'Your rank today: $rank';
  }

  @override
  String get rankUnrankedLabel => 'Your rank today: —';

  @override
  String get addEntryFab => 'Add entry';

  @override
  String get myEntriesTitle => 'My Entries';

  @override
  String get chooseCategoryTitle => 'Choose Category';

  @override
  String get chooseBookTitle => 'Choose Book';

  @override
  String get enterQtyLocationTitle => 'Quantity & Location';

  @override
  String get locationOptionalLabel => 'Location (optional)';

  @override
  String get locationHint => 'e.g. Gate, Market, Metro';

  @override
  String get addToListButton => 'Add to list';

  @override
  String saveAllButton(int count) {
    return 'Confirm & Save ($count)';
  }

  @override
  String get cartItemsTitle => 'Books to save';

  @override
  String countsAsBooks(int count) {
    return 'Counts as $count books';
  }

  @override
  String get countsAsOneBook => 'Counts as 1 book';

  @override
  String get thankYouTitle => 'Hare Krishna 🙏';

  @override
  String get thankYouSubtitle => 'Your seva has been recorded.';

  @override
  String get syncPendingLabel => 'Sync pending';

  @override
  String get editEntryTitle => 'Edit Entry';

  @override
  String get deleteEntryTitle => 'Delete Entry?';

  @override
  String get deleteEntryMessage =>
      'This will remove the entry and update today\'s count.';

  @override
  String get deleteButton => 'Delete';

  @override
  String get editButton => 'Edit';

  @override
  String get rejectedBadge => 'Rejected';

  @override
  String rejectedReasonPrefix(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get noEntriesMessage => 'No entries recorded yet.';

  @override
  String get leaderboardComingSoon => 'Live leaderboard will appear here.';

  @override
  String get leaderboardTitle => 'Leaderboard';

  @override
  String get periodToday => 'Today';

  @override
  String get periodThisWeek => 'This Week';

  @override
  String get periodMarathon => 'Marathon';

  @override
  String get scopeDevotees => 'Devotees';

  @override
  String get scopeTeams => 'Teams';

  @override
  String get noActiveMarathonMessage => 'No active marathon right now.';

  @override
  String allDevoteesHeader(int count) {
    return 'All Devotees ($count)';
  }

  @override
  String allTeamsHeader(int count) {
    return 'All Teams ($count)';
  }

  @override
  String get myRankLabel => 'My Rank';

  @override
  String get sevaPricelessFooter => 'Every devotee\'s seva is priceless.';

  @override
  String get noTeamsConfiguredMessage => 'No teams configured yet.';

  @override
  String get breakdownTitle => 'Book Breakdown';

  @override
  String get sbShortLabel => 'SB';

  @override
  String get kbShortLabel => 'KB';

  @override
  String get bgShortLabel => 'BG';

  @override
  String get reportsTabTitle => 'Reports';

  @override
  String get reportDateLabel => 'Report Date';

  @override
  String get dailyCategoryReportButton => 'Daily Category Report';

  @override
  String get devoteeWiseReportButton => 'Devotee-wise Report';

  @override
  String get reportPreviewTitle => 'Report Preview';

  @override
  String get copyButton => 'Copy';

  @override
  String get copiedMessage => 'Copied to clipboard';

  @override
  String get shareWhatsAppButton => 'Share on WhatsApp';

  @override
  String get monthlySummaryTitle => 'Monthly Summary';

  @override
  String get openLeaderboardButton => 'Open Leaderboard';

  @override
  String get csvExportTitle => 'Export as CSV';

  @override
  String get shareCsvButton => 'Share as CSV';

  @override
  String dateRangeLabel(String start, String end) {
    return '$start to $end';
  }

  @override
  String get devoteesTabTitle => 'Devotees';

  @override
  String get createTodaysReportButton => 'Aaj ki report banao';

  @override
  String get activeDevoteesCountLabel => 'Active Devotees';

  @override
  String get top3Title => 'Top 3 Today';

  @override
  String get alertsTitle => 'Alerts';

  @override
  String get noAlertsMessage => 'No alerts right now.';

  @override
  String lowStockAlert(String book, int available) {
    return 'Low stock: $book ($available left)';
  }

  @override
  String largeEntryAlert(String name, int books) {
    return 'Large entry: $name logged $books books';
  }

  @override
  String openIssueAlert(String name, int qty) {
    return 'Open issue: $name ($qty pending)';
  }

  @override
  String get inviteDevoteesTitle => 'Invite Devotees';

  @override
  String get shareInviteButton => 'Share Invite';

  @override
  String inviteMessageTemplate(String appName, String code) {
    return 'Join $appName with code $code';
  }

  @override
  String get activeBadge => 'Active';

  @override
  String get inactiveBadge => 'Inactive';

  @override
  String get teamsSectionTitle => 'Teams';

  @override
  String get createTeamButton => 'Create Team';

  @override
  String get teamNameLabel => 'Team Name';

  @override
  String get assignTeamLabel => 'Assign Team';

  @override
  String get noTeamLabel => 'No Team';

  @override
  String get personalTargetLabel => 'Personal Daily Target';

  @override
  String get changeRoleLabel => 'Role';

  @override
  String get deactivateButton => 'Deactivate';

  @override
  String get reactivateButton => 'Reactivate';

  @override
  String get lastAdminError => 'At least one active admin is required.';

  @override
  String get allTimeLabel => 'All-Time';

  @override
  String get entryReviewTitle => 'Entry Review';

  @override
  String get rejectButton => 'Reject';

  @override
  String get rejectReasonLabel => 'Rejection Reason';

  @override
  String get editedByAdminBadge => 'Edited by admin';

  @override
  String get adminSettingsTitle => 'Centre Settings';

  @override
  String get defaultDailyTargetLabel => 'Default Daily Target';

  @override
  String get lowStockDefaultLabel => 'Low-stock Threshold';

  @override
  String get largeEntryThresholdLabel => 'Large-entry Alert Threshold';

  @override
  String get saveSettingsButton => 'Save Settings';

  @override
  String get settingsSavedMessage => 'Settings saved.';

  @override
  String get inboxTitle => 'Inbox';

  @override
  String get noAnnouncementsMessage => 'No announcements yet.';

  @override
  String get newAnnouncementTitle => 'New Announcement';

  @override
  String get announcementTitleLabel => 'Title';

  @override
  String get announcementMessageLabel => 'Message';

  @override
  String get audienceAll => 'Everyone';

  @override
  String get audienceTeam => 'Team';

  @override
  String get audienceSelected => 'Selected Devotees';

  @override
  String get sendAnnouncementButton => 'Send Announcement';

  @override
  String get announcementSentMessage => 'Announcement sent';

  @override
  String get eveningReminderLabel => 'Evening devotee reminder (8 PM)';

  @override
  String get morningReminderLabel => 'Morning admin report reminder (8 AM)';

  @override
  String get marathonTitle => 'Marathon';

  @override
  String get createMarathonButton => 'Create Marathon';

  @override
  String get marathonNameLabel => 'Marathon Name';

  @override
  String get centreTargetOptionalLabel => 'Centre Target (optional)';

  @override
  String get perDevoteeTargetOptionalLabel => 'Per-devotee Target (optional)';

  @override
  String daysRemainingLabel(int days) {
    return '$days days left';
  }

  @override
  String get marathonCompleteTitle => 'Marathon Complete';

  @override
  String get shareSummaryButton => 'Share Summary';

  @override
  String get completeMarathonButton => 'End Marathon';

  @override
  String get milestonesTitle => 'Milestones';

  @override
  String get errorInternetRequired =>
      'Internet required. Please connect to the network and try again.';

  @override
  String get errorPermissionDenied =>
      'You do not have permission for this action.';
}
