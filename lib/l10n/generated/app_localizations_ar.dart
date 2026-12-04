// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مصروف';

  @override
  String get income => 'دخل';

  @override
  String get expense => 'مصروف';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get undo => 'تراجع';

  @override
  String get amount => 'المبلغ';

  @override
  String get category => 'الفئة';

  @override
  String get date => 'التاريخ';

  @override
  String get note => 'ملاحظة';

  @override
  String get transactions => 'المعاملات';

  @override
  String get addTransaction => 'معاملة جديدة';

  @override
  String get editTransaction => 'تعديل';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get noTransactions => 'لا توجد معاملات هذا الشهر';

  @override
  String get amountInvalid => 'أدخل مبلغًا أكبر من 0 (3 أرقام عشرية كحد أقصى)';

  @override
  String get categoryRequired => 'اختر فئة';

  @override
  String get transactionDeleted => 'تم حذف المعاملة';

  @override
  String get previousMonth => 'الشهر السابق';

  @override
  String get nextMonth => 'الشهر التالي';

  @override
  String get catFood => 'طعام';

  @override
  String get catTransport => 'نقل';

  @override
  String get catHome => 'سكن';

  @override
  String get catBills => 'فواتير';

  @override
  String get catHealth => 'صحة';

  @override
  String get catShopping => 'مشتريات';

  @override
  String get catLeisure => 'ترفيه';

  @override
  String get catSalary => 'راتب';

  @override
  String get catScholarship => 'منحة';

  @override
  String get catGift => 'هدية';

  @override
  String get catOther => 'أخرى';

  @override
  String get recurring => 'المتكررة';

  @override
  String get addRecurring => 'متكرر جديد';

  @override
  String get dayOfMonth => 'يوم من الشهر';

  @override
  String recurringDay(int day) {
    return 'يوم $day';
  }

  @override
  String get noRecurring => 'لا مداخيل ولا فواتير متكررة';

  @override
  String get confirm => 'تأكيد';

  @override
  String get confirmed => 'تم التأكيد';

  @override
  String get upcomingBills => 'فواتير متبقية هذا الشهر';

  @override
  String get budgets => 'الميزانيات';

  @override
  String get budgetLimit => 'الحد الشهري';

  @override
  String get noBudget => 'بلا حد';

  @override
  String get copyLastMonth => 'نسخ الشهر الماضي';

  @override
  String get nothingToCopy => 'لا ميزانيات في الشهر الماضي';

  @override
  String budgetSpentOf(String spent, String limit) {
    return '$spent من $limit';
  }

  @override
  String get safeToSpendToday => 'يمكنك صرفه اليوم';

  @override
  String get spentThisMonth => 'المصروف هذا الشهر';

  @override
  String get noBudgetSet => 'لا توجد ميزانية لهذا الشهر. حدّد الحدود';

  @override
  String get spendingByCategory => 'المصاريف حسب الفئة';

  @override
  String get latestTransactions => 'آخر المعاملات';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get envelopes => 'الأظرف';

  @override
  String get addEnvelope => 'ظرف جديد';

  @override
  String get editEnvelope => 'تعديل الظرف';

  @override
  String get noEnvelopes => 'قسّم نقودك على أظرف: الأكل، التنقل، الخروج.';

  @override
  String envelopeLeftOf(String left, String total) {
    return 'بقي $left من $total';
  }

  @override
  String get envelopeName => 'الاسم';

  @override
  String get envelopeNameHint => 'الأكل، التنقل، الخروج…';

  @override
  String get envelopeNameRequired => 'اكتب اسما';

  @override
  String get envelopeCash => 'النقود فيه';

  @override
  String get paidFrom => 'الدفع من';

  @override
  String get paidByCard => 'بطاقة أو بنك';

  @override
  String billDueTomorrow(String name) {
    return '$name للدفع غدا';
  }

  @override
  String get billRemindersChannel => 'تذكير بالفواتير';

  @override
  String get suggestedRecurring => 'يتكرر كل شهر؟';

  @override
  String get makeRecurring => 'اجعله متكررا';

  @override
  String get syncLocalOnly =>
      'محفوظ على هذا الهاتف. تبدأ المزامنة بعد تسجيل الدخول.';

  @override
  String syncPending(int count) {
    return 'بانتظار المزامنة: $count';
  }

  @override
  String get syncDone => 'تمت مزامنة كل شيء';

  @override
  String get logIn => 'تسجيل الدخول';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get yourName => 'اسمك';

  @override
  String get yourNameRequired => 'أدخل اسمك';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get emailInvalid => 'أدخل بريدا إلكترونيا صحيحا';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordRequired => 'أدخل كلمة المرور';

  @override
  String get passwordRule => '8 أحرف على الأقل، بحروف وأرقام';

  @override
  String get noAccount => 'ليس لديك حساب؟ أنشئ حسابا';

  @override
  String get haveAccount => 'لديك حساب؟ سجّل الدخول';

  @override
  String get loginFailed => 'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get signUpFailed =>
      'تعذّر إنشاء الحساب. ربما هذا البريد مستخدم من قبل.';

  @override
  String get checkEmail =>
      'أكّد حسابك عبر الرابط المرسل إلى بريدك، ثم سجّل الدخول.';
}
