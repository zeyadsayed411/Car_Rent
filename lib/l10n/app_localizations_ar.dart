// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get dashboardTitle => 'لوحة التحكم';

  @override
  String get carsNav => 'العربيات';

  @override
  String get bookingsNav => 'الحجوزات';

  @override
  String get employeesNav => 'الموظفون';

  @override
  String get settingsNav => 'الإعدادات';

  @override
  String get overviewLabel => 'نظرة عامة';

  @override
  String get dashboardSubtitle => 'ملخص أسطول الفرع والحجوزات وحركة الخزنة.';

  @override
  String get accountsTitle => 'حسابات الخزنة';

  @override
  String get accountsSubtitle =>
      'سجّل المبالغ المقبوضة والمصروفات في هذا الفرع.';

  @override
  String get cashIn => 'الوارد';

  @override
  String get cashOut => 'المنصرف';

  @override
  String get netCashFlow => 'صافي حركة الخزنة';

  @override
  String get currentMonth => 'هذا الشهر';

  @override
  String get allTransactions => 'كل الحركات';

  @override
  String get income => 'وارد';

  @override
  String get expense => 'منصرف';

  @override
  String get addTransaction => 'إضافة حركة';

  @override
  String get customerName => 'اسم العميل';

  @override
  String get amount => 'المبلغ';

  @override
  String get category => 'التصنيف';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get transactionDate => 'التاريخ';

  @override
  String get description => 'ملاحظة';

  @override
  String get relatedBooking => 'الحجز المرتبط (اختياري)';

  @override
  String get relatedCar => 'العربية المرتبطة (اختياري)';

  @override
  String get saveTransaction => 'حفظ الحركة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get noTransactions => 'لا توجد حركات خزنة حتى الآن';

  @override
  String get noTransactionsHint => 'سجّل مبلغًا مقبوضًا أو مصروفًا ليظهر هنا.';

  @override
  String get recentTransactions => 'أحدث حركات الخزنة';

  @override
  String get availableCars => 'عربيات متاحة';

  @override
  String get rentedCars => 'عربيات مؤجرة';

  @override
  String get maintenanceCars => 'في الصيانة';

  @override
  String get activeBookings => 'حجوزات نشطة';

  @override
  String get expectedBookingValue => 'قيمة الحجوزات';

  @override
  String get collectedPayments => 'مبالغ مقبوضة';

  @override
  String get expensePaid => 'مصروفات مدفوعة';

  @override
  String get addIncome => 'مبلغ مقبوض';

  @override
  String get addExpense => 'مصروف مدفوع';

  @override
  String get fuel => 'وقود';

  @override
  String get maintenance => 'صيانة';

  @override
  String get licensing => 'تراخيص وتجديدات';

  @override
  String get insurance => 'تأمين';

  @override
  String get payroll => 'رواتب';

  @override
  String get gps => 'GPS واتصالات';

  @override
  String get cleaning => 'تنظيف';

  @override
  String get rentalPayment => 'دفعة إيجار';

  @override
  String get advancePayment => 'مقدم إيجار';

  @override
  String get deposit => 'تأمين مسترد من العميل';

  @override
  String get otherIncome => 'وارد آخر';

  @override
  String get otherExpense => 'مصروف آخر';

  @override
  String get refund => 'استرداد مبلغ للعميل';

  @override
  String get cash => 'نقدي';

  @override
  String get bankTransfer => 'تحويل بنكي';

  @override
  String get card => 'بطاقة';

  @override
  String get wallet => 'محفظة إلكترونية';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'الإنجليزية';

  @override
  String get arabic => 'العربية';

  @override
  String get adminSignIn => 'تسجيل دخول الأدمن';

  @override
  String get employeeSignIn => 'تسجيل دخول الموظف';

  @override
  String get adminSubtitle => 'استخدم إيميل الشركة أو اسم المستخدم وكود الفرع.';

  @override
  String get employeeSubtitle =>
      'استخدم اسم المستخدم وكلمة المرور المؤقتة من الأدمن.';

  @override
  String get admin => 'أدمن';

  @override
  String get employee => 'موظف';

  @override
  String get companyManager => 'مدير الشركة';

  @override
  String get staffAccess => 'دخول الموظفين';

  @override
  String get branchCode => 'كود الفرع';

  @override
  String get enterBranchCode => 'اكتب كود الفرع';

  @override
  String get emailOrUsername => 'الإيميل أو اسم المستخدم';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get enterUsername => 'اكتب اسم المستخدم';

  @override
  String get password => 'كلمة المرور';

  @override
  String get enterPassword => 'اكتب كلمة المرور';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get signInToAdmin => 'تسجيل دخول الأدمن';

  @override
  String get signInAsEmployee => 'تسجيل دخول الموظف';

  @override
  String get adminAccountsNote => 'حسابات الأدمن يضيفها مالك التطبيق.';

  @override
  String get employeeAccountsNote =>
      'اطلب من أدمن الشركة اسم المستخدم وكلمة المرور.';

  @override
  String get brandHeadline => 'طريقة أذكى\nلإدارة أسطولك.';

  @override
  String get brandDescription => 'أدر العربيات والفروع والموظفين من مكان واحد.';

  @override
  String get partyName => 'العميل أو المورد';
}
