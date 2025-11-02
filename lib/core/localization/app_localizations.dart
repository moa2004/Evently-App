import 'package:flutter/material.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = <Locale>[Locale('en'), Locale('ar')];

  static const localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    _AppLocalizationsDelegate(),
  ];

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appName': 'Evently',
      'splashTagline': 'Social event planning made effortless.',
      'splashFooterTitle': 'Route',
      'splashFooterSubtitle': 'Supervised by Mohamed Nabil',
      'next': 'Next',
      'skip': 'Skip',
      'letsStart': "Let's Start",
      'language': 'Language',
      'theme': 'Theme',
      'light': 'Light',
      'dark': 'Dark',
      'english': 'English',
      'arabic': 'Arabic',
      'personalizeTitle': 'Personalize Your Experience',
      'personalizeSubtitle':
          'Choose your preferred theme and language to get started with a comfortable, tailored experience that suits your style.',
      'findEventsTitle': 'Find Events That Inspire You',
      'findEventsSubtitle':
          "Dive into a world of events crafted to fit your unique interests. Whether you're into live music, art workshops, professional networking, or simply discovering new experiences, we have something for everyone. Our curated recommendations will help you explore, connect, and make the most of every opportunity around you.",
      'planEffortlesslyTitle': 'Effortless Event Planning',
      'planEffortlesslySubtitle':
          "Take the hassle out of organizing events with our all-in-one planning tools. From setting up invites and managing RSVPs to scheduling reminders and coordinating details, we've got you covered. Plan with ease and focus on what matters – creating an unforgettable experience for you and your guests.",
      'connectFriendsTitle': 'Connect with Friends & Share Moments',
      'connectFriendsSubtitle':
          'Make every event memorable by sharing the experience with others. Our platform lets you invite friends, keep everyone in the loop, and celebrate moments together. Capture and share the excitement with your network, so you can relive the highlights and cherish the memories.',
      'login': 'Login',
      'email': 'Email',
      'password': 'Password',
      'forgotPasswordQuestion': 'Forget Password?',
      'dontHaveAccount': "Don't Have Account ?",
      'createAccount': 'Create Account',
      'or': 'Or',
      'loginWithGoogle': 'Login With Google',
      'name': 'Name',
      'confirmPassword': 'Re Password',
      'alreadyHaveAccount': 'Already Have Account ?',
      'resetPassword': 'Reset Password',
      'sendResetLink': 'Send Reset Link',
      'home': 'Home',
      'map': 'Map',
      'love': 'Love',
      'profile': 'Profile',
      'welcomeBack': 'Welcome Back',
      'all': 'All',
      'birthday': 'Birthday',
      'sport': 'Sport',
      'meeting': 'Meeting',
      'exhibition': 'Exhibition',
      'holiday': 'Holiday',
      'bookClub': 'Book Club',
      'searchEvents': 'Search for Event',
      'createEvent': 'Create Event',
      'eventTitle': 'Event Title',
      'title': 'Title',
      'eventDescription': 'Event Description',
      'eventDate': 'Event Date',
      'eventTime': 'Event Time',
      'chooseDate': 'Choose Date',
      'chooseTime': 'Choose Time',
      'chooseLocation': 'Choose Event Location',
      'location': 'Location',
      'tapLocation': 'Tap on Location To Select',
      'locationPermissionDenied':
          'Enable location permission to show your current position.',
      'locationServicesDisabled':
          'Turn on location services to use this feature.',
      'locationError': 'Something went wrong while fetching your location.',
      'locateMe': 'Locate me',
      'mapFilters': 'Map Filters',
      'reset': 'Reset',
      'apply': 'Apply',
      'addEvent': 'Add Event',
      'updateEvent': 'Update Event',
      'eventDetails': 'Event Details',
      'description': 'Description',
      'edit': 'Edit',
      'delete': 'Delete',
      'favoritesTitle': 'Favorite Events',
      'logout': 'Logout',
      'settingsLanguage': 'Language',
      'settingsTheme': 'Theme',
      'locationPlaceholder': 'Cairo, Egypt',
      'googleSignInError': 'Google sign-in is currently unavailable.',
      'invalidEmail': 'Please enter a valid email address.',
      'passwordTooShort': 'Password must be at least 6 characters.',
      'fieldRequired': 'This field is required.',
      'passwordsDoNotMatch': 'Passwords do not match.',
      'accountCreatedSuccess': 'Account created successfully!',
      'mapUnavailable': 'Map preview is unavailable on this platform.',
      'viewDetails': 'View Details',
      'noFavoritesMessage': 'Save events you love to see them here.',
      'cancel': 'Cancel',
      'deleteConfirmation': 'Are you sure you want to delete this event?',
      'profilePhotoUpdated': 'Profile photo updated successfully!',
      'profilePhotoUpdateFailed':
          'Could not update profile photo. Please try again.',
    },
    'ar': {
      'appName': 'إيفنتلي',
      'splashTagline': 'تنظيم الفعاليات الاجتماعية بكل سهولة.',
      'splashFooterTitle': 'Route',
      'splashFooterSubtitle': 'بإشراف محمد نبيل',
      'next': 'التالي',
      'skip': 'تخطي',
      'letsStart': 'لنبدأ',
      'language': 'اللغة',
      'theme': 'الثيم',
      'light': 'فاتح',
      'dark': 'داكن',
      'english': 'الإنجليزية',
      'arabic': 'العربية',
      'personalizeTitle': 'خصص تجربتك',
      'personalizeSubtitle':
          'اختر اللغة والثيم المفضل لديك لتحصل على تجربة مريحة ومصممة على ذوقك.',
      'findEventsTitle': 'اكتشف فعاليات تلهمك',
      'findEventsSubtitle':
          'انغمس في عالم من الفعاليات المصممة لتناسب اهتماماتك الفريدة. سواء كنت من عشاق الموسيقى الحية أو ورش الفنون أو اللقاءات المهنية أو تبحث عن تجارب جديدة، فلدينا ما يناسب الجميع. توصياتنا المختارة تساعدك على الاستكشاف والتواصل والاستفادة من كل فرصة من حولك.',
      'planEffortlesslyTitle': 'تخطيط الفعاليات بسهولة',
      'planEffortlesslySubtitle':
          'اجعل تنظيم الفعاليات مهمة سهلة مع أدوات التخطيط المتكاملة لدينا. من إرسال الدعوات وإدارة تأكيد الحضور إلى جدولة التذكيرات وتنسيق التفاصيل، نحن نهتم بكل شيء. خطط بسهولة وركز على الأهم - خلق تجربة لا تُنسى لك ولضيوفك.',
      'connectFriendsTitle': 'تواصل مع الأصدقاء وشارك اللحظات',
      'connectFriendsSubtitle':
          'حوّل كل فعالية إلى ذكرى لا تُنسى بمشاركتها مع الآخرين. منصتنا تتيح لك دعوة الأصدقاء، وإبقاء الجميع على اطّلاع، والاحتفال معًا. التقط اللحظات وشارك الحماس مع شبكتك لتستعيد أبرز اللحظات وتحتفظ بالذكريات.',
      'login': 'تسجيل الدخول',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'forgotPasswordQuestion': 'نسيت كلمة المرور؟',
      'dontHaveAccount': 'ليس لديك حساب؟',
      'createAccount': 'إنشاء حساب',
      'or': 'أو',
      'loginWithGoogle': 'تسجيل عبر جوجل',
      'name': 'الاسم',
      'confirmPassword': 'تأكيد كلمة المرور',
      'alreadyHaveAccount': 'لديك حساب بالفعل؟',
      'resetPassword': 'استرجاع كلمة المرور',
      'sendResetLink': 'إرسال رابط الاسترجاع',
      'home': 'الرئيسية',
      'map': 'الخريطة',
      'love': 'المفضلة',
      'profile': 'الملف الشخصي',
      'welcomeBack': 'مرحباً بعودتك',
      'all': 'الكل',
      'birthday': 'حفلة',
      'sport': 'رياضة',
      'meeting': 'اجتماع',
      'exhibition': 'معرض',
      'holiday': 'إجازة',
      'bookClub': 'كتاب',
      'searchEvents': 'ابحث عن فعالية',
      'createEvent': 'إنشاء فعالية',
      'eventTitle': 'عنوان الفعالية',
      'title': 'العنوان',
      'eventDescription': 'وصف الفعالية',
      'eventDate': 'تاريخ الفعالية',
      'eventTime': 'وقت الفعالية',
      'chooseDate': 'اختر التاريخ',
      'chooseTime': 'اختر الوقت',
      'chooseLocation': 'اختر موقع الفعالية',
      'location': 'الموقع',
      'tapLocation': 'اضغط على الخريطة لاختيار الموقع',
      'locationPermissionDenied': 'فعّل إذن الموقع لعرض موقعك الحالي.',
      'locationServicesDisabled': 'قم بتشغيل خدمات الموقع لاستخدام هذه الميزة.',
      'locationError': 'حدث خطأ أثناء تحديد موقعك.',
      'locateMe': 'حدد موقعي',
      'mapFilters': 'تصفية الخريطة',
      'reset': 'إعادة ضبط',
      'apply': 'تطبيق',
      'addEvent': 'إضافة فعالية',
      'updateEvent': 'تحديث الفعالية',
      'eventDetails': 'تفاصيل الفعالية',
      'description': 'الوصف',
      'edit': 'تعديل',
      'delete': 'حذف',
      'favoritesTitle': 'الفعاليات المفضلة',
      'logout': 'تسجيل الخروج',
      'settingsLanguage': 'اللغة',
      'settingsTheme': 'الثيم',
      'locationPlaceholder': 'القاهرة، مصر',
      'googleSignInError': 'تسجيل جوجل غير متاح حالياً.',
      'invalidEmail': 'يرجى إدخال بريد إلكتروني صحيح.',
      'passwordTooShort': 'كلمة المرور يجب أن تكون 6 أحرف على الأقل.',
      'fieldRequired': 'هذا الحقل مطلوب.',
      'passwordsDoNotMatch': 'كلمتا المرور غير متطابقتين.',
      'accountCreatedSuccess': 'تم إنشاء الحساب بنجاح!',
      'mapUnavailable': 'عرض الخريطة غير متاح على هذا الجهاز.',
      'viewDetails': 'عرض التفاصيل',
      'noFavoritesMessage': 'احفظ الفعاليات المفضلة لتظهر هنا.',
      'cancel': 'إلغاء',
      'deleteConfirmation': 'هل أنت متأكد من حذف هذه الفعالية؟',
    },
  };

  String translate(String key) {
    final values = _localizedValues[locale.languageCode];
    if (values != null && values.containsKey(key)) {
      return values[key]!;
    }
    return _localizedValues['en']?[key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
