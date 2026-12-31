import 'package:car_rent/features/auth/domain/entities/app_user.dart';
import 'package:car_rent/features/auth/domain/repositories/auth_repository.dart';
import 'package:car_rent/features/auth/presentation/pages/change_password_page.dart';
import 'package:car_rent/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:car_rent/features/cars/domain/entities/car.dart';
import 'package:car_rent/features/cars/presentation/pages/car_details_page.dart';
import 'package:car_rent/features/cars/presentation/pages/cars_page.dart';
import 'package:car_rent/features/cars/presentation/pages/update_car_status_dialog.dart';
import 'package:car_rent/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() {
    AuthViewModel.repository = _TestAuthRepository();
    AuthViewModel.currentUser = null;
  });

  testWidgets('missing Supabase setup shows a configuration message', (
    tester,
  ) async {
    await tester.pumpWidget(const SupabaseConfigurationRequiredApp());
    expect(
      find.textContaining('Supabase configuration is missing'),
      findsOneWidget,
    );
  });

  testWidgets('password visibility button shows and hides the password', (
    tester,
  ) async {
    await tester.pumpWidget(const FleetOpsApp());
    final passwordField = find.widgetWithText(TextField, 'Password');
    expect(tester.widget<TextField>(passwordField).obscureText, isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(tester.widget<TextField>(passwordField).obscureText, isFalse);
  });

  testWidgets('new password requires at least 8 characters', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ChangePasswordPage()));
    await tester.enterText(
      find.widgetWithText(TextField, 'New password'),
      '1234567',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Confirm new password'),
      '1234567',
    );
    await tester.tap(find.text('Save password and continue'));
    await tester.pump();

    expect(
      find.text('Use at least 8 characters for your new password.'),
      findsOneWidget,
    );
  });

  testWidgets('admin sign in opens the dashboard', (tester) async {
    await tester.pumpWidget(const FleetOpsApp());
    await tester.enterText(
      find.widgetWithText(TextField, 'Branch code'),
      'BR-1',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Email or username'),
      'owner@test.example',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Password'),
      'Password123!',
    );
    await tester.tap(find.text('Sign in to Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsWidgets);
    expect(AuthViewModel.currentUser?.branchId, 'branch-1');
  });

  testWidgets('employee sign in uses username and gets its assigned branch', (
    tester,
  ) async {
    await tester.pumpWidget(const FleetOpsApp());
    await tester.tap(find.text('Employee'));
    await tester.pumpAndSettle();
    expect(find.text('Branch code'), findsNothing);

    await tester.enterText(find.widgetWithText(TextField, 'Username'), 'sam');
    await tester.enterText(
      find.widgetWithText(TextField, 'Password'),
      'Password123!',
    );
    await tester.tap(find.text('Sign in as Employee'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsNothing);
    expect(find.text('Employees'), findsNothing);
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Cars'), findsWidgets);
    expect(find.text('Bookings'), findsOneWidget);
    expect(AuthViewModel.currentUser?.branchId, 'branch-2');
  });

  testWidgets('car card opens vehicle details', (tester) async {
    AuthViewModel.currentUser = _appUser(AppRole.admin);
    const car = Car(
      id: 'car-1',
      name: 'Toyota Corolla',
      category: 'Sedan',
      plate: 'ABC 123',
      dailyRate: 1500,
      status: CarRentalStatus.rented,
      chassisNumber: 'VIN-TEST-001',
      odometerKm: 42000,
      isWeddingCar: true,
      driverOption: CarDriverOption.both,
      currentRenter: 'Mona Salem',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: const CarsPage(cars: [car]),
        onGenerateRoute: (settings) => settings.name == '/cars/details'
            ? MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => CarDetailsPage(car: settings.arguments! as Car),
              )
            : null,
      ),
    );
    await tester.tap(find.text('Toyota Corolla'));
    await tester.pumpAndSettle();
    expect(find.text('VIN-TEST-001'), findsOneWidget);
    expect(find.text('Mona Salem'), findsOneWidget);
  });

  testWidgets('employees can see rentable cars and cannot add a car', (
    tester,
  ) async {
    AuthViewModel.currentUser = _appUser(AppRole.employee);
    const available = Car(
      id: 'available-1',
      name: 'Toyota Corolla',
      category: 'Sedan',
      plate: 'ABC 123',
      dailyRate: 1500,
      status: CarRentalStatus.available,
    );
    const rented = Car(
      id: 'rented-1',
      name: 'BMW 5 Series',
      category: 'Luxury',
      plate: 'XYZ 987',
      dailyRate: 2500,
      status: CarRentalStatus.rented,
    );
    const maintenance = Car(
      id: 'maintenance-1',
      name: 'Audi A4',
      category: 'Sedan',
      plate: 'MNT 004',
      dailyRate: 1800,
      status: CarRentalStatus.maintenance,
    );

    await tester.pumpWidget(
      const MaterialApp(home: CarsPage(cars: [available, rented, maintenance])),
    );

    expect(find.text('Toyota Corolla'), findsOneWidget);
    expect(find.text('BMW 5 Series'), findsOneWidget);
    expect(find.text('Audi A4'), findsNothing);
    expect(find.text('Add car'), findsNothing);
    expect(find.text('Rented'), findsWidgets);
    expect(find.text('Maintenance'), findsNothing);
    expect(find.text('Bookings'), findsOneWidget);
  });

  testWidgets('employee rental status dialog collects renter and duration', (
    tester,
  ) async {
    const car = Car(
      id: 'available-1',
      name: 'Toyota Corolla',
      category: 'Sedan',
      plate: 'ABC 123',
      dailyRate: 1500,
      status: CarRentalStatus.available,
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: UpdateCarStatusDialog(car: car, canSetMaintenance: false),
      ),
    );

    await tester.tap(find.byType(DropdownButton<CarRentalStatus>));
    await tester.pumpAndSettle();
    expect(find.text('Maintenance'), findsNothing);
    await tester.tap(find.text('Rented').last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Rented by'), findsOneWidget);
    expect(
      find.widgetWithText(TextFormField, 'Rental duration (days)'),
      findsOneWidget,
    );
  });
}

class _TestAuthRepository implements AuthRepository {
  @override
  Future<AppUser> signInAdmin({
    required String login,
    required String branchCode,
    required String password,
  }) async =>
      _user(AppRole.admin, branchCode == 'BR-1' ? 'branch-1' : 'branch-x');

  @override
  Future<AppUser> signInEmployee({
    required String username,
    required String password,
  }) async => _user(AppRole.employee, 'branch-2', username: username);

  @override
  Future<void> changePassword(String password) async {}

  @override
  Future<void> signOut() async {}

  AppUser _user(AppRole role, String branchId, {String username = 'owner'}) =>
      AppUser(
        name: role == AppRole.admin ? 'Workspace owner' : 'Sam Employee',
        email: '$username@test.example',
        role: role,
        username: username,
        companyId: 'company-1',
        branchId: branchId,
        sessionId: 'session-1',
      );
}

AppUser _appUser(AppRole role) => AppUser(
  name: role == AppRole.admin ? 'Workspace owner' : 'Sam Employee',
  email: 'user@test.example',
  username: 'user',
  companyId: 'company-1',
  branchId: 'branch-1',
  role: role,
  sessionId: 'session-1',
);
