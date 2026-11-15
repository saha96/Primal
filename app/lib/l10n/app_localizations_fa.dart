// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'پرایمال · زنجیره فاکتورها';

  @override
  String get modeLevels => 'مراحل';

  @override
  String get modeDaily => 'چالش روزانه';

  @override
  String get modeEndless => 'بی‌پایان';

  @override
  String stageLabel(int stage) {
    return 'مرحله $stage';
  }

  @override
  String dailyTitle(String date) {
    return 'پازل روزانه $date';
  }

  @override
  String get endlessTitle => 'فشار سطور بی‌پایان';

  @override
  String get scoreLabel => 'امتیاز';

  @override
  String get shotsLabel => 'شلیک‌ها';

  @override
  String get chainLabel => 'زنجیره';

  @override
  String get overdriveActive => '⚡ اووردرایو (شمارنده متوقف شد)';

  @override
  String rowPressureCountdown(int shots) {
    return 'سطر بعدی تا $shots شلیک دیگر';
  }

  @override
  String get armedShot => 'شلیک آماده';

  @override
  String get nextQueue => 'صف بعدی';

  @override
  String get stageCleared => 'مرحله به پایان رسید';

  @override
  String get dailyCleared => 'پازل روزانه حل شد';

  @override
  String get boardResolved => 'تمام کاشی‌ها با موفقیت پاکسازی شدند!';

  @override
  String get budgetExhausted => 'اتمام شلیک‌ها';

  @override
  String get endlessGameOver => 'پر شدن صفحه';

  @override
  String get endlessDefeatDesc =>
      'کاشی از خط پایانی عبور کرد. زنجیره‌های دومینویی طولانی‌تری بسازید تا سطرها متوقف شوند!';

  @override
  String get tryAgain => 'تلاش مجدد';

  @override
  String get replay => 'تکرار';

  @override
  String get nextStage => 'مرحله بعد';

  @override
  String get shareResult => 'اشتراک‌گذاری نتیجه';

  @override
  String get copiedToClipboard => 'متن اشتراک‌گذاری در حافظه کپی شد!';

  @override
  String get settingsTitle => 'تنظیمات و دسترسی‌پذیری';

  @override
  String get settingsDesc => 'شخصی‌سازی بازخورد حسی، نمایش اعداد و زبان بازی.';

  @override
  String get mathMode => 'حالت ریاضی';

  @override
  String get mathModeDesc => 'نمایش ارقام ضرب فاکتورها روی حلقه‌ها';

  @override
  String get colorblindMode => 'حالت کوررنگی';

  @override
  String get colorblindModeDesc => 'نمایش اشکال هندسی مجزا برای هر عدد اول';

  @override
  String get reducedMotion => 'کاهش انیمیشن';

  @override
  String get reducedMotionDesc => 'اجرای آنی آبشارها برای گیم‌پلی فوق‌سریع';

  @override
  String get soundEffects => 'جلوه‌های صوتی';

  @override
  String get soundEffectsDesc => 'پخش آکوردهای آکوستیک هنگام انفجار';

  @override
  String get hapticFeedback => 'بازخورد لمسی (ویبره)';

  @override
  String get hapticFeedbackDesc => 'لرزش‌های متناسب با عمق موج‌های زنجیره';

  @override
  String get languageLabel => 'زبان (Language)';

  @override
  String get languageDesc => 'تغییر زبان رابط کاربری بین فارسی و انگلیسی';

  @override
  String get onboarding1 =>
      'رنگ هماهنگ را لمس کنید تا واکنش دومینویی آغاز شود!';

  @override
  String get onboarding2 =>
      'زنجیره دومینو: ۱ شلیک ۴ موج انفجاری پیاپی می‌سازد!';

  @override
  String get onboarding3 =>
      'کاشی بهینه را انتخاب کنید تا زنجیره طولانی‌تری شکل گیرد.';

  @override
  String get onboarding4 =>
      'با نگاه به صف شلیک‌های بعدی، استراتژی خود را بچینید.';

  @override
  String get onboarding5 =>
      'کاشی‌های چندفاکتوره: فاکتورها را مرحله به مرحله تجزیه کنید.';

  @override
  String get stayTunedTitle => 'برای مراحل جدید، منتظر آپدیت‌های جدید باشید';

  @override
  String get stayTunedDesc =>
      'شما تمام ۱۵۰ مرحله کیهانی را فتح کردید!\nقلمروهای بعدی و چالش‌های فراتر از بینهایت به زودی اضافه خواهند شد.';

  @override
  String get sagaMapTitle => 'سفر به سوی اعداد اول بی‌نهایت';

  @override
  String get sagaMapSubtitle => 'نقشه ساگا · ۱۵۰ مرحله';

  @override
  String vaultMilestone(int stage) {
    return 'صندوق پاداش مرحله $stage';
  }

  @override
  String get homeLabel => 'خانه';
}
