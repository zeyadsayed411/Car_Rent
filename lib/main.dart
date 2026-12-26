import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'features/auth/presentation/pages/sign_in_page.dart';
import 'features/cars/presentation/pages/cars_page.dart';
import 'features/bookings/presentation/pages/bookings_page.dart';
import 'features/customers/presentation/pages/customers_page.dart';
import 'features/settings/presentation/pages/settings_page.dart';

void main() => runApp(const FleetOpsApp());

class FleetOpsApp extends StatelessWidget {
  const FleetOpsApp({super.key});

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
        designSize: const Size(1280, 1024),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'FleetOps',
        routes: {'/cars': (_) => const CarsPage(), '/bookings': (_) => const BookingsPage(), '/customers': (_) => const CustomersPage(), '/settings': (_) => const SettingsPage()},
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0369A1)),
          scaffoldBackgroundColor: const Color(0xFFF7F9FB),
          fontFamily: 'Arial',
        ),
        home: child,
      ),
        child: const SignInPage(),
      );
}
