import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @carsNav.
  ///
  /// In en, this message translates to:
  /// **'Cars'**
  String get carsNav;

  /// No description provided for @bookingsNav.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get bookingsNav;

  /// No description provided for @employeesNav.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get employeesNav;

  /// No description provided for @settingsNav.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsNav;

  /// No description provided for @overviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overviewLabel;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fleet, bookings and cash activity for your branch.'**
  String get dashboardSubtitle;

  /// No description provided for @accountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash accounts'**
  String get accountsTitle;

  /// No description provided for @accountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record money received and expenses paid by this branch.'**
  String get accountsSubtitle;

  /// No description provided for @cashIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get cashIn;

  /// No description provided for @cashOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get cashOut;

  /// No description provided for @netCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Net cash flow'**
  String get netCashFlow;

  /// No description provided for @currentMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get currentMonth;

  /// No description provided for @allTransactions.
  ///
  /// In en, this message translates to:
  /// **'All transactions'**
  String get allTransactions;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @addTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get addTransaction;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get customerName;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @transactionDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get transactionDate;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get description;

  /// No description provided for @relatedBooking.
  ///
  /// In en, this message translates to:
  /// **'Related booking (optional)'**
  String get relatedBooking;

  /// No description provided for @relatedCar.
  ///
  /// In en, this message translates to:
  /// **'Related car (optional)'**
  String get relatedCar;

  /// No description provided for @saveTransaction.
  ///
  /// In en, this message translates to:
  /// **'Save transaction'**
  String get saveTransaction;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No cash transactions yet'**
  String get noTransactions;

  /// No description provided for @noTransactionsHint.
  ///
  /// In en, this message translates to:
  /// **'Record a payment or expense to see it here.'**
  String get noTransactionsHint;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent cash activity'**
  String get recentTransactions;

  /// No description provided for @availableCars.
  ///
  /// In en, this message translates to:
  /// **'Available cars'**
  String get availableCars;

  /// No description provided for @rentedCars.
  ///
  /// In en, this message translates to:
  /// **'Rented cars'**
  String get rentedCars;

  /// No description provided for @maintenanceCars.
  ///
  /// In en, this message translates to:
  /// **'In maintenance'**
  String get maintenanceCars;

  /// No description provided for @activeBookings.
  ///
  /// In en, this message translates to:
  /// **'Active bookings'**
  String get activeBookings;

  /// No description provided for @expectedBookingValue.
  ///
  /// In en, this message translates to:
  /// **'Booked value'**
  String get expectedBookingValue;

  /// No description provided for @collectedPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments collected'**
  String get collectedPayments;

  /// No description provided for @expensePaid.
  ///
  /// In en, this message translates to:
  /// **'Expenses paid'**
  String get expensePaid;

  /// No description provided for @addIncome.
  ///
  /// In en, this message translates to:
  /// **'Money received'**
  String get addIncome;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense paid'**
  String get addExpense;

  /// No description provided for @fuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get fuel;

  /// No description provided for @maintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get maintenance;

  /// No description provided for @licensing.
  ///
  /// In en, this message translates to:
  /// **'Licensing and registration'**
  String get licensing;

  /// No description provided for @insurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get insurance;

  /// No description provided for @payroll.
  ///
  /// In en, this message translates to:
  /// **'Salaries'**
  String get payroll;

  /// No description provided for @gps.
  ///
  /// In en, this message translates to:
  /// **'GPS and connectivity'**
  String get gps;

  /// No description provided for @cleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get cleaning;

  /// No description provided for @rentalPayment.
  ///
  /// In en, this message translates to:
  /// **'Rental payment'**
  String get rentalPayment;

  /// No description provided for @advancePayment.
  ///
  /// In en, this message translates to:
  /// **'Advance payment'**
  String get advancePayment;

  /// No description provided for @deposit.
  ///
  /// In en, this message translates to:
  /// **'Customer deposit'**
  String get deposit;

  /// No description provided for @otherIncome.
  ///
  /// In en, this message translates to:
  /// **'Other income'**
  String get otherIncome;

  /// No description provided for @otherExpense.
  ///
  /// In en, this message translates to:
  /// **'Other expense'**
  String get otherExpense;

  /// No description provided for @refund.
  ///
  /// In en, this message translates to:
  /// **'Customer refund'**
  String get refund;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @bankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get bankTransfer;

  /// No description provided for @card.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get card;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Mobile wallet'**
  String get wallet;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @adminSignIn.
  ///
  /// In en, this message translates to:
  /// **'Admin sign in'**
  String get adminSignIn;

  /// No description provided for @employeeSignIn.
  ///
  /// In en, this message translates to:
  /// **'Employee sign in'**
  String get employeeSignIn;

  /// No description provided for @adminSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your company email or username and branch code.'**
  String get adminSubtitle;

  /// No description provided for @employeeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use the username and temporary password provided by your admin.'**
  String get employeeSubtitle;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @employee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employee;

  /// No description provided for @companyManager.
  ///
  /// In en, this message translates to:
  /// **'Company manager'**
  String get companyManager;

  /// No description provided for @staffAccess.
  ///
  /// In en, this message translates to:
  /// **'Staff access'**
  String get staffAccess;

  /// No description provided for @branchCode.
  ///
  /// In en, this message translates to:
  /// **'Branch code'**
  String get branchCode;

  /// No description provided for @enterBranchCode.
  ///
  /// In en, this message translates to:
  /// **'Enter your branch code'**
  String get enterBranchCode;

  /// No description provided for @emailOrUsername.
  ///
  /// In en, this message translates to:
  /// **'Email or username'**
  String get emailOrUsername;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @enterUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get enterUsername;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signInToAdmin.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Admin'**
  String get signInToAdmin;

  /// No description provided for @signInAsEmployee.
  ///
  /// In en, this message translates to:
  /// **'Sign in as Employee'**
  String get signInAsEmployee;

  /// No description provided for @adminAccountsNote.
  ///
  /// In en, this message translates to:
  /// **'Admin accounts are added by the application owner.'**
  String get adminAccountsNote;

  /// No description provided for @employeeAccountsNote.
  ///
  /// In en, this message translates to:
  /// **'Ask your company admin for an employee username and password.'**
  String get employeeAccountsNote;

  /// No description provided for @brandHeadline.
  ///
  /// In en, this message translates to:
  /// **'A smarter way to\nmanage your fleet.'**
  String get brandHeadline;

  /// No description provided for @brandDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage vehicles, branches and staff from one workspace.'**
  String get brandDescription;

  /// No description provided for @partyName.
  ///
  /// In en, this message translates to:
  /// **'Customer or supplier'**
  String get partyName;

  /// No description provided for @rentedBy.
  ///
  /// In en, this message translates to:
  /// **'Rented by'**
  String get rentedBy;

  /// No description provided for @rentalDurationDays.
  ///
  /// In en, this message translates to:
  /// **'Rental duration (days)'**
  String get rentalDurationDays;

  /// No description provided for @amountReceived.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get amountReceived;

  /// No description provided for @maintenanceCost.
  ///
  /// In en, this message translates to:
  /// **'Maintenance cost'**
  String get maintenanceCost;

  /// No description provided for @expectedMaintenanceDuration.
  ///
  /// In en, this message translates to:
  /// **'Expected maintenance duration (days)'**
  String get expectedMaintenanceDuration;

  /// No description provided for @maintenanceDetails.
  ///
  /// In en, this message translates to:
  /// **'Maintenance details'**
  String get maintenanceDetails;

  /// No description provided for @instapay.
  ///
  /// In en, this message translates to:
  /// **'InstaPay'**
  String get instapay;

  /// No description provided for @saveStatus.
  ///
  /// In en, this message translates to:
  /// **'Save status'**
  String get saveStatus;

  /// No description provided for @adminHistory.
  ///
  /// In en, this message translates to:
  /// **'Admin history'**
  String get adminHistory;

  /// No description provided for @latestRental.
  ///
  /// In en, this message translates to:
  /// **'Latest rental'**
  String get latestRental;

  /// No description provided for @noRentalHistory.
  ///
  /// In en, this message translates to:
  /// **'No rental history has been recorded for this vehicle.'**
  String get noRentalHistory;

  /// No description provided for @rentalDays.
  ///
  /// In en, this message translates to:
  /// **'Rental days'**
  String get rentalDays;

  /// No description provided for @started.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get started;

  /// No description provided for @expectedCompletion.
  ///
  /// In en, this message translates to:
  /// **'Expected completion'**
  String get expectedCompletion;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inProgress;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @latestMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Latest maintenance'**
  String get latestMaintenance;

  /// No description provided for @maintenanceNotes.
  ///
  /// In en, this message translates to:
  /// **'Maintenance notes'**
  String get maintenanceNotes;

  /// No description provided for @noMaintenanceHistory.
  ///
  /// In en, this message translates to:
  /// **'No maintenance history has been recorded for this vehicle.'**
  String get noMaintenanceHistory;

  /// No description provided for @vehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Vehicle details'**
  String get vehicleDetails;

  /// No description provided for @renterNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the renter name'**
  String get renterNameRequired;

  /// No description provided for @atLeastOneDay.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 1 day'**
  String get atLeastOneDay;

  /// No description provided for @paidAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount received'**
  String get paidAmountRequired;

  /// No description provided for @maintenanceCostRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the maintenance cost'**
  String get maintenanceCostRequired;

  /// No description provided for @exportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export Excel sheet'**
  String get exportExcel;

  /// No description provided for @reportExported.
  ///
  /// In en, this message translates to:
  /// **'Excel-compatible report exported.'**
  String get reportExported;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @rented.
  ///
  /// In en, this message translates to:
  /// **'Rented'**
  String get rented;

  /// No description provided for @maintenanceStatus.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get maintenanceStatus;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
