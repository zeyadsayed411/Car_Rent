import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/localization/app_locale_controller.dart';
import 'features/auth/data/repositories/supabase_auth_repository.dart';
import 'features/auth/domain/entities/app_user.dart';
import 'features/auth/presentation/viewmodels/auth_view_model.dart';
import 'features/auth/presentation/pages/sign_in_page.dart';
import 'features/dashboard/presentation/dashboard_page.dart';
import 'features/cars/presentation/pages/cars_page.dart';
import 'features/cars/presentation/pages/car_details_page.dart';
import 'features/cars/domain/entities/car.dart';
import 'features/bookings/presentation/pages/bookings_page.dart';
import 'features/employees/presentation/pages/employees_page.dart';
import 'features/settings/presentation/pages/settings_page.dart';
import 'features/accounts/presentation/pages/accounts_page.dart';
import 'l10n/app_localizations.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabasePublishableKey = String.fromEnvironment(
  'SUPABASE_PUBLISHABLE_KEY',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLocaleController.load();
  if (_supabaseUrl.isEmpty || _supabasePublishableKey.isEmpty) {
    runApp(const SupabaseConfigurationRequiredApp());
    return;
  }
  try {
    await Supabase.initialize(
      url: _supabaseUrl,
      publishableKey: _supabasePublishableKey,
    );
    AuthViewModel.repository = SupabaseAuthRepository(Supabase.instance.client);
  } catch (error) {
    runApp(SupabaseStartupErrorApp(message: error.toString()));
    return;
  }
  runApp(const FleetOpsApp());
}

class SupabaseConfigurationRequiredApp extends StatelessWidget {
  const SupabaseConfigurationRequiredApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: Locale('en'),
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Supabase configuration is missing. Create the local config and start the app with tool/run_with_supabase.ps1.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}

class SupabaseStartupErrorApp extends StatelessWidget {
  const SupabaseStartupErrorApp({required this.message, super.key});
  final String message;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Could not connect to Supabase.\n$message',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}

class FleetOpsApp extends StatelessWidget {
  const FleetOpsApp({super.key});

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
    designSize: const Size(1280, 1024),
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (context, child) => ValueListenableBuilder<Locale>(
      valueListenable: AppLocaleController.locale,
      builder: (context, locale, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'FleetOps',
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        onGenerateRoute: (settings) {
          final isAdmin = AuthViewModel.currentUser?.role == AppRole.admin;
          final requestedName = settings.name;
          final routeName =
              !isAdmin &&
                  (requestedName == '/dashboard' ||
                      requestedName == '/employees' ||
                      requestedName == '/settings' ||
                      requestedName == '/accounts')
              ? '/cars'
              : requestedName;
          final routeSettings = routeName == requestedName
              ? settings
              : RouteSettings(name: routeName);

          if (routeName == '/cars/details' && settings.arguments is Car) {
            return PageRouteBuilder<void>(
              settings: routeSettings,
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
              pageBuilder: (_, _, _) =>
                  CarDetailsPage(car: settings.arguments! as Car),
            );
          }
          final page = switch (routeName) {
            '/dashboard' => const DashboardPage(),
            '/cars' => const CarsPage(),
            '/bookings' => const BookingsPage(),
            '/employees' => const EmployeesPage(),
            '/settings' => const SettingsPage(),
            '/accounts' => const AccountsPage(),
            _ => null,
          };
          if (page == null) return null;
          return PageRouteBuilder<void>(
            settings: routeSettings,
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
            pageBuilder: (_, _, _) => page,
          );
        },
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0369A1)),
          scaffoldBackgroundColor: const Color(0xFFF7F9FB),
          fontFamily: 'Arial',
        ),
        home: child,
      ),
    ),
    child: const SignInPage(),
  );
}
