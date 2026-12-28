// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:car_rent/main.dart';
import 'package:car_rent/features/auth/data/repositories/demo_auth_repository.dart';
import 'package:car_rent/features/auth/domain/entities/app_user.dart';
import 'package:car_rent/features/auth/domain/repositories/auth_repository.dart';
import 'package:car_rent/features/auth/presentation/viewmodels/auth_view_model.dart';

void main() {
  testWidgets('Password visibility button shows and hides the password', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FleetOpsApp());

    final passwordField = find.byType(TextField).at(1);
    expect(tester.widget<TextField>(passwordField).obscureText, isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(tester.widget<TextField>(passwordField).obscureText, isFalse);

    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(tester.widget<TextField>(passwordField).obscureText, isTrue);
  });

  testWidgets('Customer signup asks for email code before opening the portal', (
    WidgetTester tester,
  ) async {
    final previousRepository = AuthViewModel.repository;
    AuthViewModel.repository = _EmailConfirmationRepository();
    addTearDown(() => AuthViewModel.repository = previousRepository);

    await tester.pumpWidget(const FleetOpsApp());
    await tester.tap(find.text('Customer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New customer? Create an account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Alex Customer');
    await tester.enterText(find.byType(TextField).at(1), 'alex@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'Customer123!');
    await tester.enterText(find.byType(TextField).at(3), 'Customer123!');
    await tester.ensureVisible(find.text('Create customer account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create customer account'));
    await tester.pumpAndSettle();

    expect(find.text('Check your email'), findsOneWidget);
    expect(find.text('Verify email and continue'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.tap(find.text('Verify email and continue'));
    await tester.pumpAndSettle();
    expect(find.text('Find your next ride'), findsOneWidget);
  });

  testWidgets('Admin sidebar selection follows the current page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FleetOpsApp());
    await tester.enterText(find.byType(TextField).at(0), 'admin@fleetops.demo');
    await tester.enterText(find.byType(TextField).at(1), 'Admin123!');
    await tester.tap(find.text('Sign in to Admin'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.directions_car_outlined).first);
    await tester.pumpAndSettle();
    expect(
      find.text('Manage your fleet, pricing and availability.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Icon>(find.byIcon(Icons.directions_car_outlined).first)
          .color,
      Colors.white,
    );
    expect(
      tester.widget<Icon>(find.byIcon(Icons.grid_view_outlined).first).color,
      isNot(Colors.white),
    );
  });

  testWidgets('Admin can sign in and see the dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FleetOpsApp());
    expect(find.text('Admin sign in'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'admin@fleetops.demo');
    await tester.enterText(find.byType(TextField).at(1), 'Admin123!');
    await tester.tap(find.text('Sign in to Admin'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Revenue Overview'), findsOneWidget);
    expect(find.text('Recent Bookings'), findsOneWidget);
  });

  testWidgets('Admin can log out from account settings', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FleetOpsApp());
    await tester.enterText(find.byType(TextField).at(0), 'admin@fleetops.demo');
    await tester.enterText(find.byType(TextField).at(1), 'Admin123!');
    await tester.tap(find.text('Sign in to Admin'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await tester.pumpAndSettle();
    expect(
      find.text('Sign out of your administrator account on this device.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Admin sign in'), findsOneWidget);
  });

  testWidgets('Customer can create an account and open the portal', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FleetOpsApp());
    await tester.tap(find.text('Customer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New customer? Create an account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Alex Customer');
    await tester.enterText(find.byType(TextField).at(1), 'alex@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'Customer123!');
    await tester.enterText(find.byType(TextField).at(3), 'Customer123!');
    await tester.ensureVisible(find.text('Create customer account'));
    await tester.tap(find.text('Create customer account'));
    await tester.pumpAndSettle();
    expect(find.text('Find your next ride'), findsOneWidget);
    expect(find.text('Recommended cars'), findsOneWidget);
  });
}

class _EmailConfirmationRepository extends DemoAuthRepository {
  @override
  Future<AppUser> signUpCustomer({
    required String name,
    required String email,
    required String password,
  }) async {
    throw EmailConfirmationRequired(email);
  }

  @override
  Future<AppUser> verifyCustomerEmail({
    required String email,
    required String token,
  }) async =>
      AppUser(name: 'Alex Customer', email: email, role: AppRole.customer);
}
