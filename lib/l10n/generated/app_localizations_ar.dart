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
  String get catFood => 'ماكلة';

  @override
  String get catCoffee => 'قهوة';

  @override
  String get catTransport => 'نقل';

  @override
  String get catLouageTaxi => 'لواج وتاكسي';

  @override
  String get catFuel => 'بنزين';

  @override
  String get catRent => 'كراء';

  @override
  String get catBills => 'فواتير الستاغ والصوناد';

  @override
  String get catPhoneRecharge => 'شحن التليفون';

  @override
  String get catInternet => 'أنترنات';

  @override
  String get catFamily => 'العايلة';

  @override
  String get catGoingOut => 'خرجات';

  @override
  String get catHealth => 'صحة ودواء';

  @override
  String get catEducation => 'قراية';

  @override
  String get catClothes => 'حوايج';

  @override
  String get catOccasions => 'مناسبات وأعياد';

  @override
  String get catOtherExpense => 'مصاريف أخرى';

  @override
  String get catSalary => 'شهرية';

  @override
  String get catFreelance => 'خدمة حرة';

  @override
  String get catFamilySupport => 'مصروف من العايلة';

  @override
  String get catOtherIncome => 'مداخيل أخرى';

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

  @override
  String get catHome => 'سكن';

  @override
  String get catShopping => 'مشتريات';

  @override
  String get catLeisure => 'ترفيه';

  @override
  String get catScholarship => 'منحة';

  @override
  String get catGift => 'هدية';

  @override
  String get catOther => 'أخرى';

  @override
  String get welcome => 'مرحبًا';

  @override
  String get currency => 'العملة';

  @override
  String get monthlyIncome => 'الدخل الشهري';

  @override
  String get payday => 'يوم الراتب';

  @override
  String get starterBudget => 'ميزانية البداية';

  @override
  String get start => 'ابدأ';

  @override
  String get pet => 'الرفيق';

  @override
  String get petHealthy => 'بصحة جيدة: ضمن الميزانية';

  @override
  String get petWorried => 'قلق: تصرف بسرعة';

  @override
  String get petSick => 'مريض: تجاوزت الميزانية';

  @override
  String petStreak(int days) {
    return 'أيام متتالية: $days';
  }

  @override
  String get wrapped => 'حصيلة الشهر';

  @override
  String get share => 'مشاركة';

  @override
  String get wrappedTopCategory => 'أكبر فئة';

  @override
  String get wrappedBiggest => 'أكبر مصروف';

  @override
  String get wrappedSaved => 'الادخار هذا الشهر';

  @override
  String get wrappedOverspent => 'تجاوزت دخلك هذا الشهر';

  @override
  String get wrappedQuietDays => 'أيام بلا مصاريف';

  @override
  String get wrappedEntries => 'المعاملات المسجلة';

  @override
  String get studentMode => 'وضع الطالب';

  @override
  String get allowanceAmount => 'المنحة أو المصروف الشهري';

  @override
  String get studentApplied => 'تم تطبيق ميزانية الطالب';

  @override
  String get canIAfford => 'هل أستطيع شراءه؟';

  @override
  String get price => 'السعر';

  @override
  String get affordYes => 'نعم';

  @override
  String get affordCareful => 'انتبه';

  @override
  String get affordNo => 'لا';

  @override
  String affordShort(String left) {
    return 'بقي $left فقط هذا الشهر بعد الفواتير.';
  }

  @override
  String affordOverBudget(String over) {
    return 'ستتجاوز ميزانية الشهر بـ $over.';
  }

  @override
  String affordEnvelope(String name, String left) {
    return 'ظرف $name يغطيه (بقي $left).';
  }

  @override
  String affordOverToday(String perDay) {
    return 'أكثر من المتاح اليوم: سيبقى $perDay لليوم.';
  }

  @override
  String affordFits(String perDay) {
    return 'ضمن المتاح اليوم: سيبقى $perDay لليوم.';
  }

  @override
  String get seasonRamadan => 'رمضان';

  @override
  String get seasonEidAdha => 'عيد الأضحى';

  @override
  String get seasonBackToSchool => 'العودة المدرسية';

  @override
  String get seasonSummer => 'الصيف';

  @override
  String seasonIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'يبدأ بعد $days يومًا',
      few: 'يبدأ بعد $days أيام',
      two: 'يبدأ بعد يومين',
      one: 'يبدأ غدًا',
      zero: 'يبدأ اليوم',
    );
    return '$_temp0';
  }

  @override
  String seasonSaveHint(String extra, String monthly) {
    return 'العام الماضي: $extra أكثر من المعتاد. ادّخر $monthly في الشهر.';
  }

  @override
  String get scanReceipt => 'مسح وصل';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get receiptUnreadable =>
      'تعذّر إيجاد المجموع في هذا الوصل. أدخل المعاملة يدويًا.';

  @override
  String get sharedBudgets => 'ميزانيات مشتركة';

  @override
  String get addSharedBudget => 'ميزانية مشتركة جديدة';

  @override
  String get noSharedBudgets =>
      'اقسم المصاريف مع شريكك، زملاء السكن أو العائلة.';

  @override
  String get sharedMembers => 'الأعضاء (بريد إلكتروني أو أسماء، مفصولة بفواصل)';

  @override
  String get sharedMembersRequired => 'أضف شخصين على الأقل';

  @override
  String get addSharedExpense => 'مصروف مشترك جديد';

  @override
  String get paidBy => 'دفعه';

  @override
  String get splitBetween => 'التقسيم بين';

  @override
  String get whoOwesWhom => 'من يدين لمن';

  @override
  String get allSettled => 'لا أحد يدين بشيء';

  @override
  String owesTo(String from, String to, String amount) {
    return '$from يدين لـ$to بـ$amount';
  }

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navMore => 'المزيد';

  @override
  String get monthSection => 'هالشهر';

  @override
  String get tools => 'أدوات';

  @override
  String get qaAdd => 'زيد';

  @override
  String get qaScan => 'سكاني';

  @override
  String get qaAfford => 'نجم؟';

  @override
  String daysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days أيام باقين',
      one: 'نهار واحد باقي',
    );
    return '$_temp0';
  }

  @override
  String get yourCash => 'الكاش متاعك';

  @override
  String get noBudgetShort => 'ما فماش ميزانية';

  @override
  String billsDue(String amount) {
    return 'فواتير جاية: $amount';
  }

  @override
  String get leftToSpend => 'باقي للمصروف';

  @override
  String get lastSixMonths => 'آخر 6 شهور';
}
