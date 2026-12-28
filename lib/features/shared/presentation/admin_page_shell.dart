import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/fleet_theme.dart';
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
      final activeRoute = ModalRoute.of(context)?.settings.name ?? '/dashboard';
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
    final selectedIndex = switch (activeRoute) {
      '/cars' => 1,
      '/bookings' => 2,
      '/customers' => 3,
      _ => 0,
    };
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        final page = switch (index) {
          1 => '/cars',
          2 => '/bookings',
          3 => '/customers',
          _ => '/dashboard',
        };
        if (page != activeRoute) Navigator.pushReplacementNamed(context, page);
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.grid_view_outlined),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.directions_car_outlined),
          label: 'Cars',
        ),
        NavigationDestination(
          icon: Icon(Icons.calendar_month_outlined),
          label: 'Bookings',
        ),
        NavigationDestination(
          icon: Icon(Icons.people_outline),
          label: 'People',
        ),
      ],
    );
  }
}
