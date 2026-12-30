import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/fleet_theme.dart';
import '../../auth/domain/entities/app_user.dart';
import '../../auth/presentation/viewmodels/auth_view_model.dart';
import '../../dashboard/presentation/dashboard_page.dart';

class AdminPageShell extends StatelessWidget {
  const AdminPageShell({
    required this.title,
    required this.subtitle,
    required this.child,
    super.key,
  });
  final String title, subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final mobile = constraints.maxWidth < Breakpoints.mobile;
      final routeName = ModalRoute.of(context)?.settings.name ?? '/dashboard';
      final activeRoute = routeName.startsWith('/cars') ? '/cars' : routeName;
      return Scaffold(
        drawer: mobile
            ? Drawer(
                child: FleetSidebar(compact: false, activeRoute: activeRoute),
              )
            : null,
        bottomNavigationBar: mobile
            ? AdminBottomNavigation(activeRoute: activeRoute)
            : null,
        body: Row(
          children: [
            if (!mobile) FleetSidebar(compact: false, activeRoute: activeRoute),
            Expanded(
              child: SafeArea(
                child: Column(
                  children: [
                    FleetTopbar(mobile: mobile),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(mobile ? 16 : 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: FleetColors.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              subtitle,
                              style: const TextStyle(color: FleetColors.muted),
                            ),
                            const SizedBox(height: 22),
                            child,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class AdminBottomNavigation extends StatelessWidget {
  const AdminBottomNavigation({required this.activeRoute, super.key});
  final String activeRoute;
  @override
  Widget build(BuildContext context) {
    final isAdmin = AuthViewModel.currentUser?.role == AppRole.admin;
    final selectedIndex = switch (activeRoute) {
      '/cars' => 1,
      '/bookings' => 2,
      '/employees' when isAdmin => 3,
      _ => 0,
    };
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        final page = switch (index) {
          1 => '/cars',
          2 => '/bookings',
          3 when isAdmin => '/employees',
          _ => '/dashboard',
        };
        if (page != activeRoute) Navigator.pushReplacementNamed(context, page);
      },
      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.grid_view_outlined),
          label: 'Home',
        ),
        const NavigationDestination(
          icon: Icon(Icons.directions_car_outlined),
          label: 'Cars',
        ),
        const NavigationDestination(
          icon: Icon(Icons.calendar_month_outlined),
          label: 'Bookings',
        ),
        if (isAdmin)
          const NavigationDestination(
            icon: Icon(Icons.people_outline),
            label: 'Employees',
          ),
      ],
    );
  }
}
