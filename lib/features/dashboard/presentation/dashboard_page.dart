import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/fleet_theme.dart';
import '../../../shared/widgets/surface_card.dart';
import '../../auth/domain/entities/app_user.dart';
import '../../auth/presentation/viewmodels/auth_view_model.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final mobile = box.maxWidth < Breakpoints.mobile;
      final compact = box.maxWidth < Breakpoints.desktop;
      final isAdmin = AuthViewModel.currentUser?.role == AppRole.admin;
      return Scaffold(
        drawer: mobile
            ? const Drawer(
                child: FleetSidebar(compact: false, activeRoute: '/dashboard'),
              )
            : null,
        bottomNavigationBar: mobile
            ? NavigationBar(
                selectedIndex: 0,
                onDestinationSelected: (index) =>
                    _goToAdminRoute(context, switch (index) {
                      1 => '/cars',
                      2 => '/bookings',
                      3 => '/employees',
                      _ => '/dashboard',
                    }),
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
              )
            : null,
        body: Row(
          children: [
            if (!mobile)
              const FleetSidebar(compact: false, activeRoute: '/dashboard'),
            Expanded(
              child: SafeArea(
                child: Column(
                  children: [
                    FleetTopbar(mobile: mobile, compact: compact),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(mobile ? 16.r : 28.r),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dashboard',
                              style: TextStyle(
                                fontSize: (mobile ? 23 : 26).sp,
                                fontWeight: FontWeight.w700,
                                color: FleetColors.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Your fleet and rental activity will appear here.',
                              style: TextStyle(color: FleetColors.muted),
                            ),
                            const SizedBox(height: 24),
                            const _WorkspaceEmptyState(),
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

class FleetSidebar extends StatelessWidget {
  const FleetSidebar({
    required this.compact,
    required this.activeRoute,
    super.key,
  });
  final bool compact;
  final String activeRoute;
  @override
  Widget build(BuildContext context) {
    final name = AuthViewModel.currentUser?.name.trim();
    final accountName = name == null || name.isEmpty ? 'Administrator' : name;
    return Container(
      width: compact ? 76 : 256,
      color: FleetColors.navy,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: FleetColors.blue,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(Icons.local_taxi, color: Colors.white),
              ),
              if (!compact)
                const Padding(
                  padding: EdgeInsets.only(left: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FleetOps',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'MODERATOR',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 10,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 32),
          _NavTile(
            icon: Icons.grid_view_outlined,
            label: 'Dashboard',
            selected: activeRoute == '/dashboard',
            compact: compact,
            onTap: () => _goToAdminRoute(context, '/dashboard'),
          ),
          _NavTile(
            icon: Icons.directions_car_outlined,
            label: 'Cars',
            selected: activeRoute == '/cars',
            compact: compact,
            onTap: () => _goToAdminRoute(context, '/cars'),
          ),
          _NavTile(
            icon: Icons.calendar_month_outlined,
            label: 'Bookings',
            selected: activeRoute == '/bookings',
            compact: compact,
            onTap: () => _goToAdminRoute(context, '/bookings'),
          ),
          if (AuthViewModel.currentUser?.role == AppRole.admin)
            _NavTile(
              icon: Icons.people_outline,
              label: 'Employees',
              selected: activeRoute == '/employees',
              compact: compact,
              onTap: () => _goToAdminRoute(context, '/employees'),
            ),
          const Spacer(),
          if (!compact)
            const Padding(
              padding: EdgeInsets.only(left: 8, bottom: 8),
              child: Text(
                'WORKSPACE',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 10,
                  letterSpacing: 1.3,
                ),
              ),
            ),
          _NavTile(
            icon: Icons.settings_outlined,
            label: 'Settings',
            selected: activeRoute == '/settings',
            compact: compact,
            onTap: () => _goToAdminRoute(context, '/settings'),
          ),
          const SizedBox(height: 12),
          Container(
            padding: EdgeInsets.all(compact ? 4 : 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: compact ? 14 : 18,
                  backgroundColor: const Color(0xFF0EA5E9),
                  child: Text(
                    accountName.substring(0, 1).toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 9 : 12,
                    ),
                  ),
                ),
                if (!compact)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            accountName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Text(
                            'Administrator',
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _goToAdminRoute(BuildContext context, String route) {
  if (ModalRoute.of(context)?.settings.name == route) return;
  Navigator.pushReplacementNamed(context, route);
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.label,
    this.selected = false,
    this.onTap,
    this.compact = false,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool compact;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 42,
        padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1E293B) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: compact
            ? Center(
                child: Icon(
                  icon,
                  color: selected ? Colors.white : const Color(0xFF94A3B8),
                  size: 19,
                ),
              )
            : Row(
                children: [
                  Icon(
                    icon,
                    color: selected ? Colors.white : const Color(0xFF94A3B8),
                    size: 19,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFFCBD5E1),
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
      ),
    ),
  );
}

class FleetTopbar extends StatelessWidget {
  const FleetTopbar({required this.mobile, this.compact = false, super.key});
  final bool mobile;
  final bool compact;
  @override
  Widget build(BuildContext context) => Container(
    height: 68.h,
    padding: EdgeInsets.symmetric(horizontal: mobile ? 12.w : 28.w),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: FleetColors.line)),
    ),
    child: Row(
      children: [
        if (mobile)
          Builder(
            builder: (context) => IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu),
            ),
          )
        else
          const Text(
            'Overview',
            style: TextStyle(color: FleetColors.muted, fontSize: 13),
          ),
        const Spacer(),
        IconButton(
          onPressed: null,
          icon: const Badge(
            smallSize: 7,
            child: Icon(Icons.notifications_none, color: FleetColors.muted),
          ),
        ),
        if (!mobile)
          const CircleAvatar(
            radius: 16,
            backgroundColor: Color(0xFFE0F2FE),
            child: Text(
              'A',
              style: TextStyle(
                color: FleetColors.blue,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    ),
  );
}

class _WorkspaceEmptyState extends StatelessWidget {
  const _WorkspaceEmptyState();

  @override
  Widget build(BuildContext context) => const SurfaceCard(
    child: Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.space_dashboard_outlined,
            color: FleetColors.blue,
            size: 30,
          ),
          SizedBox(height: 14),
          Text(
            'No workspace activity yet',
            style: TextStyle(
              color: FleetColors.ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Fleet metrics and booking activity will appear after the workspace has real vehicle and reservation records.',
            style: TextStyle(color: FleetColors.muted, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}
