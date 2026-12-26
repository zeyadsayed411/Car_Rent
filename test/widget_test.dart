// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:car_rent/main.dart';

void main() {
  testWidgets('Admin can sign in and see the dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const FleetOpsApp());
    expect(find.text('Admin sign in'), findsOneWidget);
    await tester.tap(find.text('Sign in to Admin'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Revenue Overview'), findsOneWidget);
    expect(find.text('Recent Bookings'), findsOneWidget);
  });

  testWidgets('Customer can open the customer portal', (WidgetTester tester) async {
    await tester.pumpWidget(const FleetOpsApp());
    await tester.tap(find.text('Customer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in to Customer account'));
    await tester.pumpAndSettle();
    expect(find.text('Find your next ride'), findsOneWidget);
    expect(find.text('Recommended cars'), findsOneWidget);
  });
}
