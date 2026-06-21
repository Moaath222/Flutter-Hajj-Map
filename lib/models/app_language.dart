import 'package:flutter/widgets.dart';

/// The language the user picked on the welcome screen. Drives both the text
/// direction and every piece of UI/label text across the map.
enum AppLanguage {
  english,
  arabic;

  bool get isArabic => this == AppLanguage.arabic;

  Locale get locale => isArabic ? const Locale('ar') : const Locale('en');

  TextDirection get direction =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  // ---- UI strings -----------------------------------------------------------

  // Onboarding (sign-in & car selection).
  String get signInHeading => isArabic ? 'لنبدأ' : 'Get started';
  String get signInSubtitle =>
      isArabic ? 'تصفّح مكة المكرمة دون حساب' : 'Browse Mecca without an account';
  String get signInAsVisitor => isArabic ? 'الدخول كضيف' : 'Sign in as visitor';
  String get carQuestion => isArabic ? 'ما هي سيارتك؟' : 'What is your car?';
  String get carSubtitle => isArabic
      ? 'سنستخدمها كمؤشّرك المتحرّك على الخريطة'
      : "We'll use it as your moving marker on the map";

  // "Go to any screen" menu.
  String get goTo => isArabic ? 'الانتقال إلى' : 'Go to';
  String get menuWelcome => isArabic ? 'الترحيب واللغة' : 'Welcome & language';
  String get menuSignIn => isArabic ? 'تسجيل الدخول' : 'Sign in';
  String get menuChooseCar => isArabic ? 'اختيار السيارة' : 'Choose your car';
  String get menuMap => isArabic ? 'الخريطة' : 'Map';

  String get mapTitle => isArabic ? 'مكة المكرمة' : 'Mecca';
  String get hajjRite => isArabic ? 'من مناسك الحج' : 'Ḥajj rite';

  // Destination confirmation sheet.
  String get confirmDestinationTitle =>
      isArabic ? 'الذهاب إلى هذه النقطة؟' : 'Go to this spot?';
  String get confirmDestinationSubtitle =>
      isArabic ? 'الوجهة المحددة على الخريطة' : 'Selected point on the map';
  String get startRideAction => isArabic ? 'ابدأ الرحلة' : 'Start ride';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get arrived =>
      isArabic ? 'لقد وصلت إلى وجهتك' : 'You have arrived at your destination';

  /// A rough driving ETA (assumes ~24 km/h city traffic).
  String eta(double metres) {
    final mins = (metres / 400).ceil().clamp(1, 90);
    return isArabic ? '$mins دقيقة تقريبًا' : '~$mins min';
  }
  String get legendTitle => isArabic ? 'حالة الطرق' : 'Street status';
  String get driving => isArabic ? 'جارٍ التوجّه' : 'Driving';
  String get stopRide => isArabic ? 'إيقاف الرحلة' : 'Stop ride';
  String get zoomIn => isArabic ? 'تكبير' : 'Zoom in';
  String get zoomOut => isArabic ? 'تصغير' : 'Zoom out';
  String get myLocationTooltip => isArabic ? 'موقعي الحالي' : 'Show my location';
  String get recenter =>
      isArabic ? 'العودة إلى الكعبة' : 'Recentre on the Kaaba';
  String get setLocation =>
      isArabic ? 'تحديد موقعي يدويًا' : 'Set my location manually';
  String get setLocationHint =>
      isArabic ? 'انقر على الخريطة لتحديد موقعك' : 'Tap the map to place your location';
  String get changeLanguage => isArabic ? 'تغيير اللغة' : 'Change language';
  String get locationUpdated =>
      isArabic ? 'تم تحديث موقعك' : 'Your location was updated';
  String get locationUnavailable => isArabic
      ? 'تعذّر تحديد الموقع — تحقّق من الأذونات وخدمات الموقع.'
      : 'Location unavailable — check permissions and that location services are on.';
  String get outsideMecca => isArabic
      ? 'يبدو أنك خارج مكة — سيتم استخدام نقطة قرب الحرم.'
      : 'You appear to be outside Mecca — keeping a start point near the Haram.';

  /// Distance formatted with a localized unit (m/km · م/كم).
  String distance(double metres) {
    if (metres >= 1000) {
      final km = (metres / 1000).toStringAsFixed(1);
      return isArabic ? '$km كم' : '$km km';
    }
    final v = metres.round();
    return isArabic ? '$v م' : '$v m';
  }
}

/// Exposes the chosen [AppLanguage] to the widget subtree below the map, so
/// leaf widgets (cards, badges, the legend…) can localize themselves.
class LanguageScope extends InheritedWidget {
  const LanguageScope({
    super.key,
    required this.language,
    required super.child,
  });

  final AppLanguage language;

  static AppLanguage of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LanguageScope>();
    return scope?.language ?? AppLanguage.english;
  }

  @override
  bool updateShouldNotify(LanguageScope oldWidget) =>
      language != oldWidget.language;
}
