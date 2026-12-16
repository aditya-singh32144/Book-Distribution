// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'पुस्तक वितरण';

  @override
  String get appSubtitle => 'इस्कॉन मंदिर संकीर्तन सेवा';

  @override
  String greeting(String name) {
    return 'हरे कृष्ण 🙏, $name';
  }

  @override
  String get splashTagline => 'श्रील प्रभुपाद की पुस्तकों की सेवा';

  @override
  String get loginTitle => 'संकीर्तन में स्वागत है';

  @override
  String get loginSubtitle =>
      'पुस्तक वितरण दर्ज करने के लिए अपने मोबाइल नंबर से साइन इन करें।';

  @override
  String get phoneNumberLabel => 'मोबाइल नंबर';

  @override
  String get phoneNumberHint => '98765 43210';

  @override
  String get sendOtpButton => 'ओटीपी भेजें';

  @override
  String get verifyOtpButton => 'ओटीपी सत्यापित करें';

  @override
  String otpPrompt(String phone) {
    return '$phone पर भेजा गया 6 अंकों का ओटीपी दर्ज करें';
  }

  @override
  String resendOtpIn(int seconds) {
    return '$seconds सेकंड में पुनः भेजें';
  }

  @override
  String get resendOtpButton => 'ओटीपी पुनः भेजें';

  @override
  String get changePhoneButton => 'मोबाइल नंबर बदलें';

  @override
  String get authErrorInvalidPhone =>
      'कृपया सही 10 अंकों का मोबाइल नंबर दर्ज करें।';

  @override
  String get authErrorInvalidOtp =>
      '6 अंकों का ओटीपी सही नहीं है। कृपया पुनः प्रयास करें।';

  @override
  String get authErrorTooManyRequests =>
      'बहुत अधिक प्रयास हुए। कृपया थोड़ी देर बाद पुनः प्रयास करें।';

  @override
  String get authErrorNetwork =>
      'इंटरनेट उपलब्ध नहीं है। कृपया नेटवर्क जांचें और पुनः प्रयास करें।';

  @override
  String get authErrorSessionExpired =>
      'ओटीपी की समय-सीमा समाप्त हो गई। कृपया नया ओटीपी मंगाएं।';

  @override
  String get authErrorFirebaseSetup =>
      'फ़ायरबेस अभी कॉन्फ़िगर नहीं है। फ़ोन साइन-इन के लिए flutterfire configure चलाएं।';

  @override
  String get authErrorUnknown =>
      'अभी साइन इन नहीं हो सका। कृपया पुनः प्रयास करें।';

  @override
  String get profileSetupTitle => 'आपका परिचय';

  @override
  String get profileSetupSubtitle =>
      'अपना नाम लिखें और अपने मंदिर केंद्र से जुड़ें।';

  @override
  String get fullNameLabel => 'पूरा नाम';

  @override
  String get fullNameHint => 'अपना नाम लिखें';

  @override
  String get photoOptionalLabel => 'फ़ोटो जोड़ें (वैकल्पिक)';

  @override
  String get changePhotoLabel => 'फ़ोटो बदलें';

  @override
  String get joinCentreOption => 'मौजूदा केंद्र से जुड़ें';

  @override
  String get createCentreOption => 'नया केंद्र बनाएं';

  @override
  String get centreCodeLabel => 'केंद्र कोड (6 अक्षर)';

  @override
  String get centreCodeHint => 'जैसे HARE12';

  @override
  String get centreNameLabel => 'केंद्र का नाम';

  @override
  String get centreNameHint => 'मंदिर या केंद्र का नाम लिखें';

  @override
  String get completeSetupButton => 'आगे बढ़ें';

  @override
  String get errorNameRequired => 'कृपया अपना पूरा नाम लिखें।';

  @override
  String get errorCentreCodeInvalid =>
      'कृपया सही 6 अक्षरों का केंद्र कोड दर्ज करें।';

  @override
  String get errorCentreNotFound =>
      'इस कोड से कोई केंद्र नहीं मिला। कृपया कोड जांचें।';

  @override
  String get errorCentreNameRequired => 'कृपया केंद्र का नाम लिखें।';

  @override
  String get errorGeneric => 'कुछ त्रुटि हुई। कृपया पुनः प्रयास करें।';

  @override
  String get homeTitle => 'संकीर्तन गृह';

  @override
  String get homeReadyTitle => 'प्रारंभिक संरचना तैयार है';

  @override
  String get homeReadySubtitle =>
      'थीम, हिन्दी/अंग्रेजी भाषा, पुस्तक गणना नियम और नेविगेशन सेट हो चुके हैं।';

  @override
  String roleHomePlaceholder(String role) {
    return 'आपकी भूमिका: $role। आगे की स्क्रीन यहाँ जुड़ेंगी।';
  }

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get languageSectionTitle => 'भाषा';

  @override
  String get languageHindi => 'हिन्दी (Hindi)';

  @override
  String get languageEnglish => 'English';

  @override
  String get editProfileSectionTitle => 'प्रोफ़ाइल';

  @override
  String get saveProfileButton => 'प्रोफ़ाइल सहेजें';

  @override
  String get profileSavedMessage => 'प्रोफ़ाइल अपडेट हो गई।';

  @override
  String get logoutButton => 'लॉग आउट';

  @override
  String get logoutConfirmTitle => 'लॉग आउट करें?';

  @override
  String get logoutConfirmMessage =>
      'दोबारा साइन इन करने के लिए आपको मोबाइल नंबर फिर से सत्यापित करना होगा।';

  @override
  String get cancelButton => 'रद्द करें';

  @override
  String get retryButton => 'पुनः प्रयास करें';

  @override
  String get loadingMessage => 'लोड हो रहा है...';

  @override
  String get emptyTitle => 'अभी यहाँ कुछ नहीं है';

  @override
  String get roleDevotee => 'भक्त';

  @override
  String get roleTeamLeader => 'टीम लीडर';

  @override
  String get roleAdmin => 'प्रशासक';

  @override
  String get loadCatalogButton => 'पुस्तक सूची लोड करें';

  @override
  String catalogLoadedMessage(int count) {
    return 'पुस्तक सूची लोड हो गई ($count पुस्तकें)।';
  }

  @override
  String get loadDemoDataButton => 'DEMO डेटा लोड करें';

  @override
  String get demoDataLoadedMessage => 'DEMO डेटा लोड हो गया।';

  @override
  String get stockTabTitle => 'स्टॉक';

  @override
  String get issueReturnTabTitle => 'निर्गमन / वापसी';

  @override
  String get teamIssuesTabTitle => 'टीम निर्गमन';

  @override
  String get allCategories => 'सभी';

  @override
  String get categoryMahaBig => 'महा बड़ी';

  @override
  String get categoryBig => 'बड़ी';

  @override
  String get categoryMedium => 'मध्यम';

  @override
  String get categorySmall => 'छोटी';

  @override
  String get languageAll => 'सभी';

  @override
  String get languageHiShort => 'हिन्दी';

  @override
  String get languageEnShort => 'अंग्रेजी';

  @override
  String get searchBooksHint => 'पुस्तक खोजें...';

  @override
  String get searchDevoteeHint => 'भक्त खोजें...';

  @override
  String get totalLabel => 'कुल';

  @override
  String get issuedLabel => 'दी गई';

  @override
  String get availableLabel => 'उपलब्ध';

  @override
  String get lowBadge => 'कम';

  @override
  String get stockAayaButton => 'स्टॉक आया';

  @override
  String get adjustStockButton => 'सुधार';

  @override
  String get receiveStockTitle => 'स्टॉक प्राप्त करें (स्टॉक आया)';

  @override
  String get adjustStockTitle => 'स्टॉक सुधार';

  @override
  String get selectBookLabel => 'पुस्तक चुनें';

  @override
  String get quantityLabel => 'मात्रा';

  @override
  String get noteOptionalLabel => 'टिप्पणी (वैकल्पिक)';

  @override
  String get reasonRequiredLabel => 'कारण (अनिवार्य)';

  @override
  String get errorReasonRequired => 'कृपया सुधार का कारण लिखें।';

  @override
  String get errorQuantityPositive => 'मात्रा 0 से अधिक होनी चाहिए।';

  @override
  String get errorInsufficientStock => 'पर्याप्त उपलब्ध स्टॉक नहीं है।';

  @override
  String get confirmActionTitle => 'पुष्टि करें';

  @override
  String get confirmButton => 'पुष्टि करें';

  @override
  String get stockReceivedMessage => 'स्टॉक जुड़ गया';

  @override
  String get stockAdjustedMessage => 'स्टॉक अपडेट हो गया';

  @override
  String get undoButton => 'वापस लें';

  @override
  String get stockUndoneMessage => 'अंतिम स्टॉक प्रविष्टि वापस ली गई';

  @override
  String get movementHistoryTitle => 'स्टॉक इतिहास';

  @override
  String get noMovementsMessage => 'अभी कोई स्टॉक गतिविधि नहीं है।';

  @override
  String get noBooksFoundMessage =>
      'कोई पुस्तक नहीं मिली। कृपया पुस्तक सूची लोड करें।';

  @override
  String get issueBooksLabel => 'पुस्तक दें';

  @override
  String get returnBooksLabel => 'वापसी / बिक्री';

  @override
  String get selectDevoteeLabel => 'भक्त चुनें';

  @override
  String get addBooksLabel => 'पुस्तकें जोड़ें';

  @override
  String get reviewAndConfirmButton => 'जांचें और पुष्टि करें';

  @override
  String get issueSuccessMessage => 'पुस्तकें सफलतापूर्वक दी गईं';

  @override
  String get returnSuccessMessage => 'वापसी और बिक्री दर्ज हो गई';

  @override
  String get noOpenIssuesMessage => 'इस भक्त के लिए कोई खुला निर्गमन नहीं है।';

  @override
  String get returnedLabel => 'वापस';

  @override
  String get soldLabel => 'वितरित';

  @override
  String remainingDiffLabel(int diff) {
    return 'शेष अंतर: $diff';
  }

  @override
  String get matchedLabel => 'मिलान सही';

  @override
  String hisaabMismatchWarning(int sold, int logged) {
    return 'हिसाब में अंतर: $sold वितरित बनाम $logged दर्ज प्रविष्टियाँ।';
  }

  @override
  String get noTeamIssuesMessage => 'आपकी टीम में कोई खुला निर्गमन नहीं है।';

  @override
  String get movementTypeReceive => 'प्राप्ति';

  @override
  String get movementTypeIssue => 'निर्गमन';

  @override
  String get movementTypeReturn => 'वापसी';

  @override
  String get movementTypeAdjust => 'सुधार';

  @override
  String get todayLabel => 'आज';

  @override
  String get thisWeekLabel => 'इस सप्ताह';

  @override
  String get marathonTotalLabel => 'मैराथन कुल';

  @override
  String dailyTargetProgress(int done, int target) {
    return '$done / $target पुस्तकें';
  }

  @override
  String get myBooksTitle => 'मेरी पुस्तकें';

  @override
  String get issuedToMeLabel => 'मुझे दी गईं';

  @override
  String get soldByMeLabel => 'वितरित';

  @override
  String get balanceWithMeLabel => 'मेरे पास शेष';

  @override
  String rankChipLabel(int rank) {
    return 'आज आपकी रैंक: $rank';
  }

  @override
  String get rankUnrankedLabel => 'आज आपकी रैंक: —';

  @override
  String get addEntryFab => 'आज की एंट्री';

  @override
  String get myEntriesTitle => 'मेरी प्रविष्टियाँ';

  @override
  String get chooseCategoryTitle => 'श्रेणी चुनें';

  @override
  String get chooseBookTitle => 'पुस्तक चुनें';

  @override
  String get enterQtyLocationTitle => 'मात्रा और स्थान';

  @override
  String get locationOptionalLabel => 'स्थान (वैकल्पिक)';

  @override
  String get locationHint => 'जैसे मंदिर गेट, बाज़ार, मेट्रो';

  @override
  String get addToListButton => 'सूची में जोड़ें';

  @override
  String saveAllButton(int count) {
    return 'पुष्टि करें और सहेजें ($count)';
  }

  @override
  String get cartItemsTitle => 'सहेजने के लिए पुस्तकें';

  @override
  String countsAsBooks(int count) {
    return '$count पुस्तकों के बराबर';
  }

  @override
  String get countsAsOneBook => '1 पुस्तक के बराबर';

  @override
  String get thankYouTitle => 'हरे कृष्ण 🙏';

  @override
  String get thankYouSubtitle => 'आपकी सेवा दर्ज हो गई है।';

  @override
  String get syncPendingLabel => 'सिंक बाकी';

  @override
  String get editEntryTitle => 'प्रविष्टि सुधारें';

  @override
  String get deleteEntryTitle => 'प्रविष्टि हटाएं?';

  @override
  String get deleteEntryMessage =>
      'यह प्रविष्टि हट जाएगी और आज की गिनती अपडेट होगी।';

  @override
  String get deleteButton => 'हटाएं';

  @override
  String get editButton => 'सुधारें';

  @override
  String get rejectedBadge => 'अस्वीकृत';

  @override
  String rejectedReasonPrefix(String reason) {
    return 'कारण: $reason';
  }

  @override
  String get noEntriesMessage => 'अभी कोई प्रविष्टि दर्ज नहीं है।';

  @override
  String get leaderboardComingSoon => 'लाइव लीडरबोर्ड यहाँ दिखेगा।';

  @override
  String get leaderboardTitle => 'लीडरबोर्ड';

  @override
  String get periodToday => 'आज';

  @override
  String get periodThisWeek => 'इस सप्ताह';

  @override
  String get periodMarathon => 'मैराथन';

  @override
  String get scopeDevotees => 'भक्त';

  @override
  String get scopeTeams => 'टीम';

  @override
  String get noActiveMarathonMessage => 'अभी कोई सक्रिय मैराथन नहीं है।';

  @override
  String allDevoteesHeader(int count) {
    return 'सभी भक्त ($count)';
  }

  @override
  String allTeamsHeader(int count) {
    return 'सभी टीमें ($count)';
  }

  @override
  String get myRankLabel => 'मेरी रैंक';

  @override
  String get sevaPricelessFooter => 'हर भक्त की सेवा अनमोल है।';

  @override
  String get noTeamsConfiguredMessage => 'अभी कोई टीम नहीं बनाई गई है।';

  @override
  String get breakdownTitle => 'पुस्तकों का विवरण';

  @override
  String get sbShortLabel => 'श्रीमद्भागवतम्';

  @override
  String get kbShortLabel => 'कृष्ण बुक';

  @override
  String get bgShortLabel => 'भगवद्गीता';

  @override
  String get reportsTabTitle => 'रिपोर्ट्स';

  @override
  String get reportDateLabel => 'रिपोर्ट की तारीख';

  @override
  String get dailyCategoryReportButton => 'दैनिक श्रेणी रिपोर्ट';

  @override
  String get devoteeWiseReportButton => 'भक्त-वार रिपोर्ट';

  @override
  String get reportPreviewTitle => 'रिपोर्ट पूर्वावलोकन';

  @override
  String get copyButton => 'कॉपी करें';

  @override
  String get copiedMessage => 'क्लिपबोर्ड पर कॉपी हो गया';

  @override
  String get shareWhatsAppButton => 'व्हाट्सएप पर साझा करें';

  @override
  String get monthlySummaryTitle => 'मासिक सारांश';

  @override
  String get openLeaderboardButton => 'लीडरबोर्ड खोलें';

  @override
  String get csvExportTitle => 'CSV निर्यात';

  @override
  String get shareCsvButton => 'CSV के रूप में साझा करें';

  @override
  String dateRangeLabel(String start, String end) {
    return '$start से $end';
  }

  @override
  String get devoteesTabTitle => 'भक्त';

  @override
  String get createTodaysReportButton => 'आज की रिपोर्ट बनाओ';

  @override
  String get activeDevoteesCountLabel => 'सक्रिय भक्त';

  @override
  String get top3Title => 'आज के शीर्ष 3';

  @override
  String get alertsTitle => 'सूचनाएं';

  @override
  String get noAlertsMessage => 'अभी कोई चेतावनी नहीं है।';

  @override
  String lowStockAlert(String book, int available) {
    return 'कम स्टॉक: $book ($available शेष)';
  }

  @override
  String largeEntryAlert(String name, int books) {
    return 'बड़ी प्रविष्टि: $name ने $books पुस्तकें दर्ज कीं';
  }

  @override
  String openIssueAlert(String name, int qty) {
    return 'बाकी निर्गमन: $name ($qty शेष)';
  }

  @override
  String get inviteDevoteesTitle => 'भक्तों को आमंत्रित करें';

  @override
  String get shareInviteButton => 'आमंत्रण साझा करें';

  @override
  String inviteMessageTemplate(String appName, String code) {
    return '$appName से जुड़ें — केंद्र कोड: $code';
  }

  @override
  String get activeBadge => 'सक्रिय';

  @override
  String get inactiveBadge => 'निष्क्रिय';

  @override
  String get teamsSectionTitle => 'टीमें';

  @override
  String get createTeamButton => 'टीम बनाएं';

  @override
  String get teamNameLabel => 'टीम का नाम';

  @override
  String get assignTeamLabel => 'टीम चुनें';

  @override
  String get noTeamLabel => 'कोई टीम नहीं';

  @override
  String get personalTargetLabel => 'व्यक्तिगत दैनिक लक्ष्य';

  @override
  String get changeRoleLabel => 'भूमिका';

  @override
  String get deactivateButton => 'निष्क्रिय करें';

  @override
  String get reactivateButton => 'पुनः सक्रिय करें';

  @override
  String get lastAdminError => 'कम से कम एक सक्रिय प्रशासक आवश्यक है।';

  @override
  String get allTimeLabel => 'कुल योग';

  @override
  String get entryReviewTitle => 'प्रविष्टि समीक्षा';

  @override
  String get rejectButton => 'अस्वीकार करें';

  @override
  String get rejectReasonLabel => 'अस्वीकृति का कारण';

  @override
  String get editedByAdminBadge => 'प्रशासक द्वारा संपादित';

  @override
  String get adminSettingsTitle => 'केंद्र सेटिंग्स';

  @override
  String get defaultDailyTargetLabel => 'डिफ़ॉल्ट दैनिक लक्ष्य';

  @override
  String get lowStockDefaultLabel => 'कम स्टॉक सीमा';

  @override
  String get largeEntryThresholdLabel => 'बड़ी प्रविष्टि सीमा';

  @override
  String get saveSettingsButton => 'सेटिंग्स सहेजें';

  @override
  String get settingsSavedMessage => 'सेटिंग्स सहेजी गईं।';

  @override
  String get inboxTitle => 'सूचनाएं';

  @override
  String get noAnnouncementsMessage => 'अभी कोई सूचना नहीं है।';

  @override
  String get newAnnouncementTitle => 'नई सूचना';

  @override
  String get announcementTitleLabel => 'शीर्षक';

  @override
  String get announcementMessageLabel => 'संदेश';

  @override
  String get audienceAll => 'सभी भक्त';

  @override
  String get audienceTeam => 'टीम';

  @override
  String get audienceSelected => 'चुने हुए भक्त';

  @override
  String get sendAnnouncementButton => 'सूचना भेजें';

  @override
  String get announcementSentMessage => 'सूचना भेज दी गई';

  @override
  String get eveningReminderLabel => 'शाम का भक्त अनुस्मारक (8 PM)';

  @override
  String get morningReminderLabel => 'सुबह की रिपोर्ट अनुस्मारक (8 AM)';

  @override
  String get marathonTitle => 'मैराथन';

  @override
  String get createMarathonButton => 'मैराथन बनाएं';

  @override
  String get marathonNameLabel => 'मैराथन का नाम';

  @override
  String get centreTargetOptionalLabel => 'केंद्र लक्ष्य (वैकल्पिक)';

  @override
  String get perDevoteeTargetOptionalLabel => 'प्रति भक्त लक्ष्य (वैकल्पिक)';

  @override
  String daysRemainingLabel(int days) {
    return '$days दिन बाकी';
  }

  @override
  String get marathonCompleteTitle => 'मैराथन पूर्ण';

  @override
  String get shareSummaryButton => 'सारांश साझा करें';

  @override
  String get completeMarathonButton => 'मैराथन समाप्त करें';

  @override
  String get milestonesTitle => 'उपलब्धियां';

  @override
  String get errorInternetRequired =>
      'इंटरनेट चाहिए। कृपया नेटवर्क से जुड़ें और पुनः प्रयास करें।';

  @override
  String get errorPermissionDenied => 'इस कार्य के लिए आपको अनुमति नहीं है।';
}
