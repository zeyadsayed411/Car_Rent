import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/fleet_theme.dart';
import '../../dashboard/presentation/dashboard_page.dart';

class AdminPageShell extends StatelessWidget {
  const AdminPageShell({required this.title, required this.subtitle, required this.child, super.key});
  final String title, subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
        final mobile = constraints.maxWidth < Breakpoints.mobile;
        return Scaffold(
          drawer: mobile ? const Drawer(child: FleetSidebar(compact: false)) : null,
          bottomNavigationBar: mobile ? const AdminBottomNavigation() : null,
          body: Row(children: [
            if (!mobile) const FleetSidebar(compact: false),
            Expanded(child: SafeArea(child: Column(children: [
              FleetTopbar(mobile: mobile),
              Expanded(child: SingleChildScrollView(padding: EdgeInsets.all(mobile ? 16 : 28), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: FleetColors.ink)), const SizedBox(height: 6), Text(subtitle, style: const TextStyle(color: FleetColors.muted)), const SizedBox(height: 22), child]))),
            ]))),
          ]),
        );
      });
}

class AdminBottomNavigation extends StatelessWidget {
  const AdminBottomNavigation({super.key});
  @override
  Widget build(BuildContext context) => NavigationBar(onDestinationSelected: (index) { if (index == 0) { Navigator.popUntil(context, (route) => route.isFirst); return; } final page = switch (index) { 1 => '/cars', 2 => '/bookings', _ => '/customers' }; Navigator.pushNamed(context, page); }, destinations: const [NavigationDestination(icon: Icon(Icons.grid_view_outlined), label: 'Home'), NavigationDestination(icon: Icon(Icons.directions_car_outlined), label: 'Cars'), NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'Bookings'), NavigationDestination(icon: Icon(Icons.people_outline), label: 'People')]);
}
