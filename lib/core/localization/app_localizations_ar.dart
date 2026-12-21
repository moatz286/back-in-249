// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get language => 'اللغة ';

  @override
  String get retry => 'أعد المحاولة!';

  @override
  String get home => 'الصفحة الرئيسية';

  @override
  String get search => 'بحث';

  @override
  String get feature_coming_soon => 'الميزة قادمة قريباً!';

  @override
  String get post_reported => 'تم الإبلاغ عن المنشور';

  @override
  String get albumPermissionDenied => 'تم رفض إذن الوصول إلى الألبوم';

  @override
  String get suggested => 'مقترح';

  @override
  String get suggestedUsers => 'الاصدقاء المقترحين';

  @override
  String get aboutApp => 'عن التطبيق';

  @override
  String get done => 'تم';

  @override
  String get userDetailsNotAvailable => 'بيانات المستخدم غير متوفرة';

  @override
  String get userName => 'اسم المستخدم';

  @override
  String get delete_account => 'حذف الحساب';

  @override
  String get handlerNoAtSymbol => 'لا يمكن أن يحتوي المعرّف على رمز @';

  @override
  String get handlerNoSpaces => 'لا يمكن أن يحتوي المعرّف على مسافات';

  @override
  String get skip => 'تخطي';

  @override
  String get failedToToggleFollow => 'فشل في تبديل المتابعة';

  @override
  String get sendRequest => 'إرسال طلب';

  @override
  String get handlerAlreadyTaken => 'هذا المعرّف مستخدم بالفعل';

  @override
  String get handlerTooShort => 'يجب أن يتكون المعرّف من 3 أحرف على الأقل';

  @override
  String get user_unblocked => 'تم الغاء حظر المستخدم';

  @override
  String get label_unblock => 'الغاء الحظر';

  @override
  String get you_have_blocked_this_user => 'لقد قمت بحظر هذا المستخدم';

  @override
  String get post_reported_for => 'تم الابلاغ عن المنشور بسبب:';

  @override
  String get user_reported_for => 'تم الابلاغ عن المستخدم بسبب:';

  @override
  String get report_user => 'الابلاغ عن مستخدم';

  @override
  String get youAreBlocked => 'لقد تم حظرك';

  @override
  String get user_blocked => 'تم حظر المستخدم';

  @override
  String get label_report => 'ابلاغ';

  @override
  String get label_block => 'حظر';

  @override
  String get label_are_you_sure => 'هل تريد حذف المنشور؟';

  @override
  String get post_deleted => 'تم حذف المنشور';

  @override
  String get report_post => 'الابلاغ عن منشور';

  @override
  String get spam => 'غير مرغوب فيه';

  @override
  String get inappropriate_content => 'محتوى غير لائق';

  @override
  String get harassment => 'تحرش';

  @override
  String get violence_racism => 'ترويج للعنف او العنصرية';

  @override
  String get addPost => 'إضافة منشور';

  @override
  String get postButton => 'نشر';

  @override
  String get location => 'الموقع...';

  @override
  String get caption => 'التعليق...';

  @override
  String get noImagesSelected => 'لم يتم اختيار أي صور';

  @override
  String get postAdded => 'تمت إضافة المنشور';

  @override
  String get error => 'خطأ';

  @override
  String errorUploadingImage(Object error) {
    return 'خطأ في رفع الصورة: $error';
  }

  @override
  String get photosPermissionDenied => 'تم رفض إذن الصور';

  @override
  String get bookmarks => 'الإشارات المرجعية';

  @override
  String errorLoading(Object error) {
    return 'خطأ: $error';
  }

  @override
  String get noBookmarks => 'لم تقم بإضافة أي منشورات للإشارات المرجعية';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get errorLoadingPost => 'خطأ في تحميل المنشور';

  @override
  String get postNotFound => 'لم يتم العثور على المنشور';

  @override
  String get forgotPassword => 'هل نسيت كلمة السر؟';

  @override
  String get followingUsers => 'جاري تحميل المستخدمين الذين تتابعهم...';

  @override
  String get followSuggestionsDescription =>
      'تابع المستخدمين لرؤية منشوراتهم في مخططك الزمني.';

  @override
  String get noFollowRequests => 'لا توجد طلبات متابعة';

  @override
  String get errorLoadingRequests => 'خطأ في تحميل الطلبات';

  @override
  String get handlerMinLength =>
      'يجب أن يكون المعرّف مكونًا من 3 أحرف على الأقل';

  @override
  String get handlerMaxLength => 'يجب ان لا يتجاوز المعرف 15 حرف';

  @override
  String get errorUpdatingProfile => 'خطأ في تحديث الملف الشخصي';

  @override
  String get addReaction => 'أضافة تفاعل';

  @override
  String get notifications => 'الأشعارات';

  @override
  String get error_fetching_notifications => 'خطأ في تحميل الأشعارات';

  @override
  String get no_notifications => 'لا توجد إشعارات';

  @override
  String get markAllAsRead => 'تعليم الكل كمقروء';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get clearAllNotificationsTitle => 'مسح جميع الإشعارات؟';

  @override
  String get clearAllNotificationsMessage =>
      'سيؤدي هذا إلى إزالة جميع إشعاراتك ولا يمكن التراجع عنه.';

  @override
  String get followedYou => 'قام بمتابعتك';

  @override
  String get reactToYourPost => 'تفاعل مع منشورك';

  @override
  String get user => 'مستخدم';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get requested => 'في انتظار التأكيد';

  @override
  String get noCaption => 'لا يوجد تعليق';

  @override
  String get noLocation => 'لا يوجد موقع';

  @override
  String get sign_up => 'انشاء';

  @override
  String get sign_in => 'دخول';

  @override
  String get label_name => 'الاسم';

  @override
  String get label_email => 'البريد الإلكتروني';

  @override
  String get label_password => 'كلمة المرور';

  @override
  String get label_confirm_password => 'تأكيد كلمة المرور';

  @override
  String get error_no_internet => 'لا يوجد اتصال بالإنترنت';

  @override
  String get error_invalid_email => 'عنوان البريد الإلكتروني غير صالح';

  @override
  String get error_user_not_found =>
      'لم يتم العثور على مستخدم. يرجى التحقق من بيانات الاعتماد الخاصة بك';

  @override
  String get error_wrong_password =>
      'كلمة المرور خاطئة, يرجى المحاولة مرة أخرى';

  @override
  String get error_general => 'حدث خطأ. يرجى المحاولة مرة أخرى';

  @override
  String get button_create_account => 'إنشاء حساب';

  @override
  String get button_already_have_account => 'هل لديك حساب بالفعل؟ تسجيل الدخول';

  @override
  String get button_sign_in_with_google => 'تسجيل الدخول باستخدام Google';

  @override
  String get error_fix_form => 'يرجى إصلاح الأخطاء باللون الأحمر قبل الإرسال';

  @override
  String get register => 'التسجيل';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get confirm_password_prompt => 'يرجى تأكيد كلمة المرور';

  @override
  String get confirm_password_mismatch => 'كلمات المرور غير متطابقة';

  @override
  String get error_enter_name => 'يرجى إدخال الاسم';

  @override
  String get error_enter_email => 'يرجى إدخال بريدك الإلكتروني';

  @override
  String get error_enter_password => 'يرجى إدخال كلمة المرور';

  @override
  String get error_password_length =>
      'يجب أن تكون كلمة المرور مكونة من 6 أحرف على الأقل';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get noPostsYet => 'لا توجد منشورات بعد';

  @override
  String get followRequestsTitle => 'طلبات المتابعة';

  @override
  String followRequests(Object number) {
    return 'لديك $number طلبات متابعة.';
  }

  @override
  String get accept => 'قبول';

  @override
  String get decline => 'رفض';

  @override
  String get post => 'منشور';

  @override
  String get searchForUsers => 'البحث عن مستخدمين';

  @override
  String get feed => 'المخطط الزمني';

  @override
  String get darkMode => 'الوضع الليلي';

  @override
  String appVersion(Object string) {
    return 'الأصدار: $string';
  }

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get termsOfService => 'شروط الخدمة';

  @override
  String get settings => 'الأعدادات';

  @override
  String get addedToBookmarks => 'تمت الإضافة إلى الإشارات المرجعية';

  @override
  String get removedFromBookmarks => 'تمت الإزالة من الإشارات المرجعية';

  @override
  String get tryFollowing => 'حاول متابعة الأشخاص أو إضافة منشور';

  @override
  String label_Reactions(Object ReactionsCount) {
    return 'تفاعل$ReactionsCount';
  }

  @override
  String get label_show_more => 'عرض المزيد';

  @override
  String get label_show_less => 'عرض أقل';

  @override
  String get postUnavailable => 'المنشور ده ما موجود تاني';

  @override
  String get unknownUser => 'مستخدم غير معروف';

  @override
  String get label_no_bio => 'لا يوجد ملف تعريفي ';

  @override
  String get label_added_to_bookmarks => 'تمت إضافته إلى المفضلة';

  @override
  String get label_removed_from_bookmarks => 'تمت إزالته من المفضلة';

  @override
  String get label_delete_post => 'حذف المنشور؟';

  @override
  String get label_share_post => 'مشاركة المنشور';

  @override
  String get label_delete => 'حذف';

  @override
  String get label_edit => 'تعديل';

  @override
  String get label_save => 'حفظ';

  @override
  String get label_cancel => 'إلغاء';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي بنجاح';

  @override
  String get profileNotUpdated => 'لم يتم تحديث الملف الشخصي';

  @override
  String get privateAccount => 'حساب خاص';

  @override
  String get accountSettings => 'إعدادات الحساب';

  @override
  String get camera => 'الكاميرا';

  @override
  String get gallery => 'المعرض';

  @override
  String get name => 'الاسم';

  @override
  String get bio => 'السيرة';

  @override
  String get handler => 'اسم المستخدم';

  @override
  String get updateProfile => 'تحديث الملف الشخصي';

  @override
  String get follow => 'تابع';

  @override
  String get unfollow => 'إلغاء المتابعة';

  @override
  String get following => 'يتابع';

  @override
  String get followers => 'المتابعين';

  @override
  String get posts => 'المنشورات';

  @override
  String get filter => 'تصفية';

  @override
  String get filterByLocation => 'المكان';

  @override
  String get filterByDate => 'الفترة الزمنية';

  @override
  String get clearFilters => 'مسح';

  @override
  String get applyFilters => 'تطبيق';

  @override
  String get noPostsMatchFilter => 'ما في ذكريات مطابقة للفلتر';

  @override
  String get memoryMap => 'خريطة الذكريات';

  @override
  String get pickOnMap => 'حدد على الخريطة';

  @override
  String get pinnedOnMap => 'تم التحديد على الخريطة';

  @override
  String get confirmLocation => 'استخدم هذا المكان';

  @override
  String get tapMapToPin => 'أو اضغط على الخريطة لتحديد المكان';

  @override
  String get noPinnedMemories =>
      'ما في ذكريات محددة على الخريطة لسه. حدد مكان لما تنشر.';

  @override
  String get searchUsersTab => 'المستخدمون';

  @override
  String get searchPostsTab => 'المنشورات';

  @override
  String get searchForPosts => 'ابحث في الذكريات بالمكان أو التعليق';

  @override
  String get aboutTitle => 'عن Back in 249';

  @override
  String get versionLabel => 'الإصدار';

  @override
  String get aboutDescriptionTitle => 'الحكاية شنو؟';

  @override
  String get aboutDescription =>
      'Back in 249 هو مكان ذكريات السودان. شارك صورك، وشوف لحظات من كل ركن في البلد، وارجع لأهلك وللأماكن البتشتاق ليها.';

  @override
  String get aboutFeaturesTitle => 'التطبيق بيدّيك شنو؟';

  @override
  String get aboutFeatures =>
      '• شارك صورك وذكرياتك\n• ابقى قريب من أهلك وصحابك\n• اكتشف ذكريات من كل أنحاء السودان\n• دوّر وفلتر بالمكان والتاريخ، وشوف الذكريات على الخريطة\n• إشعارات تعرّفك بأي جديد';

  @override
  String get aboutCreditsTitle => 'اتعمل بحب';

  @override
  String get aboutCredits => 'اتعمل بحب للسودان.\nفي الذاكرة · لن ننسى';

  @override
  String get aboutSupport => 'الدعم';

  @override
  String get aboutWebsite => 'الموقع';

  @override
  String get aboutEmailCopied => 'تم نسخ الإيميل!';

  @override
  String get aboutFeedbackTitle => 'رأيك يهمنا';

  @override
  String get aboutRatedThanks => 'شكراً على تقييمك!';

  @override
  String get aboutRatePlay => 'قيّمنا في Play Store';

  @override
  String get aboutThanks =>
      'شكراً ليكم على استخدام Back in 249، دعمكم هو الدافع لينا.';

  @override
  String get welcomeTitle1 => 'رجّعنا لسودان زمان';

  @override
  String get welcomeDesc1 => 'اتونس بذكريات بلدنا الحلوة.';

  @override
  String get welcomeTitle2 => 'ابقى قريب من ناسك';

  @override
  String get welcomeDesc2 => 'تابع أهلك وصحابك وشارك معاهم لحظاتك الحلوة.';

  @override
  String get welcomeTitle3 => 'يلا نبدأ';

  @override
  String get welcomeDesc3 => 'سجّل وارجع بالذاكرة لأيام زمان.';

  @override
  String get searchTrending => 'الأكتر تفاعل';

  @override
  String get searchRecent => 'الأحدث';

  @override
  String get noUsersFound => 'ما لقينا زول بالاسم ده';

  @override
  String get authError => 'في مشكلة في تسجيل الدخول';

  @override
  String get cannotSharePost => 'ما بتقدر تشارك البوست ده';

  @override
  String get errorSharing => 'حصلت مشكلة وقت المشاركة';

  @override
  String get signedInSuccess => 'تم تسجيل الدخول!';

  @override
  String get signInFailed => 'فشل تسجيل الدخول';

  @override
  String get chooseImages => 'اختار الصور';

  @override
  String get userNotAuthenticated => 'سجّل دخولك الأول';

  @override
  String get userNotRegistered => 'الحساب ده ما مسجّل لسه';

  @override
  String get noImagesUploaded => 'ما اتحملت أي صورة';

  @override
  String get failedToPickImages => 'ما قدرنا نختار الصور';

  @override
  String get enableNotifications => 'فعّل الإشعارات';

  @override
  String get shareCheckOutPost => 'شوف الذكرى دي في Back in 249!';

  @override
  String get shareByLabel => 'بواسطة';

  @override
  String get shareGetApp => 'حمّل التطبيق';

  @override
  String shareProfileText(String name) {
    return 'شوف بروفايل $name في Back in 249!';
  }

  @override
  String get updateAvailableTitle => 'في تحديث جديد';

  @override
  String get updateAvailableBody =>
      'في نسخة جديدة من Back in 249 فيها تحسينات وإصلاحات.';

  @override
  String get updateNow => 'حدّث هسي';

  @override
  String get updateLater => 'بعدين';

  @override
  String get updateDownloaded => 'التحديث اتحمل. أعد التشغيل عشان يكتمل.';

  @override
  String get updateRestart => 'أعد التشغيل';

  @override
  String get galleryTitle => 'اختار الصور';

  @override
  String get galleryDone => 'تم';

  @override
  String get galleryAllowAccess => 'اسمح بالوصول للصور';

  @override
  String get galleryEmpty => 'ما في صور هنا';

  @override
  String get noInternetBanner => 'لا يوجد اتصال بالإنترنت';

  @override
  String get backOnlineBanner => 'رجع الاتصال';

  @override
  String get noInternetSignIn =>
      'ما في اتصال بالإنترنت. اتأكد من الواي فاي أو بيانات الموبايل وجرّب تاني.';

  @override
  String get blockedAccounts => 'الحسابات المحظورة';

  @override
  String get noBlockedAccounts => 'ما عملت بلوك لأي زول.';

  @override
  String get searchPeople => 'ابحث عن ناس';

  @override
  String get followSuggestionsDone =>
      'تمام! تابعنا الحسابات العامة، والحسابات الخاصة جاها طلب المتابعة.';

  @override
  String get followFailed => 'ما قدرنا نتابع هسّه. اتأكد من النت وجرّب تاني.';

  @override
  String get followBack => 'تابعو بالمثل';

  @override
  String get peopleYouMayKnow => 'ناس ممكن تعرفهم';

  @override
  String get suggestedForYou => 'مقترح ليك';

  @override
  String get followsYou => 'بتابعك';

  @override
  String get seeAll => 'شوف الكل';

  @override
  String get photoDate => 'تاريخ الصورة';

  @override
  String get addPhotoDate => 'أضف تاريخ الصورة';

  @override
  String get filledFromPhoto => 'الموقع والتاريخ اتعبّوا من الصورة';

  @override
  String uploadingProgress(int current, int total) {
    return 'جاري رفع الصورة $current من $total';
  }

  @override
  String get uploadFailedRetry => 'ما قدرنا نكمّل النشر. صورك وكلامك محفوظين.';

  @override
  String get muteUser => 'كتم';

  @override
  String get unmute => 'إلغاء الكتم';

  @override
  String get userMuted => 'اتكتم. ما حتشوف بوستاتو في صفحتك.';

  @override
  String get mutedAccounts => 'الحسابات المكتومة';

  @override
  String get noMutedAccounts => 'ما كتمت أي زول.';

  @override
  String get undo => 'تراجع';

  @override
  String get cancel => 'إلغاء';

  @override
  String get deleteAccountTitle => 'تحذف حسابك؟';

  @override
  String get deleteAccountBody =>
      'ده بمسح ملفك وبوستاتك وصورك ومتابعينك نهائي. ما في رجعة.';

  @override
  String get deleteAccountPasswordHint => 'اكتب كلمة السر عشان تأكد';

  @override
  String get deleteAccountConfirm => 'احذف نهائي';

  @override
  String get deleteAccountWrongPassword => 'كلمة السر دي غلط.';

  @override
  String get deleteAccountFailed =>
      'ما قدرنا نحذف الحساب. اتأكد من النت وجرب تاني.';

  @override
  String get accountSetPrivate => 'الحساب بقى خاص';

  @override
  String get accountSetPublic => 'الحساب بقى عام';

  @override
  String unfollowConfirmTitle(String name) {
    return 'تشيل المتابعة من $name؟';
  }

  @override
  String get unfollowConfirmBody => 'بوستاتو حتختفي من الفيد بتاعك.';

  @override
  String get locationApproximate =>
      'الموقع اتقرّب لحوالي كيلو عشان خصوصيتك. حرّك الدبوس لو عايز تغيّرو.';

  @override
  String get errorLoadingProfile => 'ما قدرنا نفتح الملف.';

  @override
  String get languageChangedTo => 'اللغة اتغيرت للعربي';

  @override
  String get openSettings => 'افتح الإعدادات';

  @override
  String get galleryPermissionNeeded =>
      'اسمح بالوصول للصور عشان تختار من الاستوديو.';

  @override
  String get photosEmpty => 'ما في صور في الألبوم ده لسه.';

  @override
  String get dateFilledFromPhoto => 'التاريخ اتعبى من الصورة';

  @override
  String get a11yReact => 'تفاعل';

  @override
  String get a11yShare => 'شارك';

  @override
  String get a11yBookmark => 'احفظ';

  @override
  String get a11yMoreOptions => 'خيارات تانية';

  @override
  String get a11yClose => 'اقفل';

  @override
  String get a11yMenu => 'القائمة';

  @override
  String get a11yTogglePassword => 'أظهر أو أخفي كلمة السر';

  @override
  String get a11yClear => 'امسح';

  @override
  String get reviewPhotos => 'راجع الصور';

  @override
  String get seeWhoReacted => 'شوف منو تفاعل';

  @override
  String get noReactionsYet => 'لسه ما في تفاعلات';

  @override
  String reactedBy(int count) {
    return 'التفاعلات ($count)';
  }

  @override
  String get a11yRemovePhoto => 'شيل الصورة';

  @override
  String get a11yAddPhoto => 'زيد صور';

  @override
  String a11yRate(int stars) {
    return 'قيّم $stars نجوم';
  }

  @override
  String a11yPostPhoto(String name) {
    return 'صورة من $name';
  }

  @override
  String get verifyEmailTitle => 'أكّد بريدك الإلكتروني';

  @override
  String get verifyEmailBody =>
      'أرسلنا رابطاً إلى هذا البريد. افتحه لإكمال التسجيل، ثم ارجع إلى هنا.';

  @override
  String get verifyEmailCheckSpam =>
      'لم تجده؟ تحقّق من مجلد الرسائل غير المرغوب فيها.';

  @override
  String get verifyEmailDone => 'أكّدته';

  @override
  String get verifyEmailNotYet =>
      'لم يتم التأكيد بعد. افتح الرابط في البريد أولاً.';

  @override
  String get verifyEmailResend => 'أعد إرسال الرابط';

  @override
  String verifyEmailResendIn(int seconds) {
    return 'إعادة الإرسال بعد $seconds ث';
  }

  @override
  String get verifyEmailSent => 'تم إرسال الرابط. تحقّق من بريدك.';

  @override
  String get verifyEmailTooMany =>
      'محاولات كثيرة. انتظر بضع دقائق ثم حاول مجدداً.';

  @override
  String get verifyEmailFailed => 'حدث خطأ. تحقّق من اتصالك وحاول مجدداً.';

  @override
  String get verifyEmailWrong => 'البريد خطأ؟ سجّل من جديد';

  @override
  String get verifyEmailWrongConfirm =>
      'سيُحذف الحساب الذي أنشأته للتو، لتتمكن من التسجيل مجدداً بالبريد الصحيح.';

  @override
  String get verifyEmailWrongAction => 'احذف وابدأ من جديد';

  @override
  String get emailReminderText =>
      'أكّد بريدك الإلكتروني حتى تتمكن من استعادة حسابك إذا سجّلت الخروج أو نسيت كلمة السر.';

  @override
  String get emailReminderSentText =>
      'أرسلنا رابطاً إلى هذا البريد. افتحه، ثم اضغط «تم».';

  @override
  String get emailReminderSend => 'أرسل الرابط';

  @override
  String get emailReminderLater => 'لاحقاً';

  @override
  String get emailReminderDone => 'تم';

  @override
  String get emailReminderConfirmed => 'تم تأكيد بريدك. شكراً!';

  @override
  String get changeEmail => 'تغيير البريد الإلكتروني';

  @override
  String get changeEmailHint =>
      'يبقى بريدك كما هو حتى تفتح الرابط الذي نرسله إلى البريد الجديد.';

  @override
  String get changeEmailNew => 'البريد الجديد';

  @override
  String get changeEmailPassword => 'كلمة السر الحالية';

  @override
  String get changeEmailPasswordEmpty => 'أدخل كلمة السر الحالية.';

  @override
  String get changeEmailInvalid => 'أدخل بريداً إلكترونياً صحيحاً.';

  @override
  String get changeEmailSame => 'هذا هو بريدك الحالي.';

  @override
  String get changeEmailWrongPassword => 'كلمة السر غير صحيحة.';

  @override
  String get changeEmailInUse => 'هذا البريد مستخدم في حساب آخر.';

  @override
  String get changeEmailSentTitle => 'تحقّق من بريدك الجديد';

  @override
  String changeEmailSentBody(String email) {
    return 'أرسلنا رابطاً إلى $email. افتحه للتحويل إلى هذا البريد، ثم سجّل الدخول به مجدداً.';
  }

  @override
  String get emailReminderChangePending =>
      'افتح الرابط الذي أرسلناه إلى بريدك الجديد، ثم اضغط «تم» وسجّل الدخول به مجدداً.';

  @override
  String get searchPlacesHint => 'ابحث عن مكان';

  @override
  String get searchPlacesNone =>
      'لم نجد أماكن. جرّب كتابة أخرى، أو اضغط على الخريطة.';

  @override
  String get searchPlacesFailed =>
      'تعذّر البحث. تحقّق من اتصالك، أو اضغط على الخريطة.';
}
