import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/fleet_theme.dart';
import '../../../shared/widgets/surface_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final mobile = box.maxWidth < Breakpoints.mobile;
      final compact = box.maxWidth < Breakpoints.desktop;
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
                      3 => '/customers',
                      _ => '/dashboard',
                    }),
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
                              'Welcome back, Marcus. Here’s what’s happening today.',
                              style: TextStyle(color: FleetColors.muted),
                            ),
                            const SizedBox(height: 24),
                            StatsGrid(width: box.maxWidth),
                            const SizedBox(height: 24),
                            if (box.maxWidth >= 720)
                              const Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 3, child: RevenueCard()),
                                  SizedBox(width: 18),
                                  Expanded(flex: 2, child: FleetCard()),
                                ],
                              )
                            else
                              const Column(
                                children: [
                                  RevenueCard(),
                                  SizedBox(height: 18),
                                  FleetCard(),
                                ],
                              ),
                            const SizedBox(height: 24),
                            RecentBookings(mobile: mobile),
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
  Widget build(BuildContext context) => Container(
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
        _NavTile(
          icon: Icons.people_outline,
          label: 'Customers',
          selected: activeRoute == '/customers',
          compact: compact,
          onTap: () => _goToAdminRoute(context, '/customers'),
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
                  'MV',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 9 : 12,
                  ),
                ),
              ),
              if (!compact)
                const Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Marcus Vance',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Administrator',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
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
        if (!mobile && !compact)
          Container(
            width: 230,
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: FleetColors.canvas,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: FleetColors.line),
            ),
            child: const Row(
              children: [
                Icon(Icons.search, size: 18, color: FleetColors.muted),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Search anything...',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: FleetColors.muted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        IconButton(
          onPressed: () {},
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
              'M',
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

class StatsGrid extends StatelessWidget {
  const StatsGrid({required this.width, super.key});
  final double width;
  @override
  Widget build(BuildContext context) {
    final items = [
      (
        'Total Revenue',
        '\$24,580.00',
        '+12.5%',
        Icons.account_balance_wallet_outlined,
      ),
      ('Active Rentals', '48', '+8.2%', Icons.key_outlined),
      ('Available Cars', '32', '+4.3%', Icons.directions_car_outlined),
      (
        'Pending Requests',
        '12',
        'Needs review',
        Icons.pending_actions_outlined,
      ),
    ];
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: width < 600
          ? 2
          : width < 1000
          ? 2
          : 4,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: width < 600 ? 1.45 : 1.7,
      children: items.map((item) => _StatCard(item)).toList(),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.item);
  final (String, String, String, IconData) item;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.$1,
                style: const TextStyle(color: FleetColors.muted, fontSize: 12),
              ),
            ),
            Icon(item.$4, color: FleetColors.blue, size: 18),
          ],
        ),
        const Spacer(),
        Text(
          item.$2,
          style: const TextStyle(
            color: FleetColors.ink,
            fontSize: 21,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          item.$3,
          style: TextStyle(
            color: item.$3.contains('review')
                ? const Color(0xFFD97706)
                : const Color(0xFF16815D),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class RevenueCard extends StatelessWidget {
  const RevenueCard({super.key});
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _CardHeading('Revenue Overview', 'Monthly revenue performance'),
        const SizedBox(height: 24),
        SizedBox(
          height: 178,
          child: CustomPaint(
            painter: _ChartPainter(),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 12),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Jan',
              style: TextStyle(color: FleetColors.muted, fontSize: 10),
            ),
            Text(
              'Feb',
              style: TextStyle(color: FleetColors.muted, fontSize: 10),
            ),
            Text(
              'Mar',
              style: TextStyle(color: FleetColors.muted, fontSize: 10),
            ),
            Text(
              'Apr',
              style: TextStyle(color: FleetColors.muted, fontSize: 10),
            ),
            Text(
              'May',
              style: TextStyle(color: FleetColors.muted, fontSize: 10),
            ),
            Text(
              'Jun',
              style: TextStyle(color: FleetColors.muted, fontSize: 10),
            ),
          ],
        ),
      ],
    ),
  );
}

class FleetCard extends StatelessWidget {
  const FleetCard({super.key});
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _CardHeading('Fleet Status', 'Current vehicle availability'),
        const SizedBox(height: 22),
        Center(
          child: SizedBox(
            width: 136,
            height: 136,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: .72,
                    strokeWidth: 12,
                    backgroundColor: FleetColors.line,
                    color: FleetColors.blue,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '72%',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                        color: FleetColors.ink,
                      ),
                    ),
                    Text(
                      'Available',
                      style: TextStyle(fontSize: 11, color: FleetColors.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const _LegendRow('Available', '32', FleetColors.blue),
        const SizedBox(height: 10),
        const _LegendRow('Rented', '18', Color(0xFF38BDF8)),
        const SizedBox(height: 10),
        const _LegendRow('Maintenance', '6', Color(0xFFE2E8F0)),
      ],
    ),
  );
}

class _LegendRow extends StatelessWidget {
  const _LegendRow(this.label, this.value, this.color);
  final String label, value;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          label,
          style: const TextStyle(color: FleetColors.muted, fontSize: 12),
        ),
      ),
      Text(
        value,
        style: const TextStyle(
          color: FleetColors.ink,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    ],
  );
}

class RecentBookings extends StatelessWidget {
  const RecentBookings({required this.mobile, super.key});
  final bool mobile;
  static const rows = [
    ('Olivia Rhye', 'BMW 5 Series', 'May 12 – May 16', '\$640.00', 'Approved'),
    (
      'Phoenix Baker',
      'Mercedes C-Class',
      'May 13 – May 18',
      '\$720.00',
      'Pending',
    ),
    ('Lana Steiner', 'Audi A4', 'May 14 – May 17', '\$555.00', 'Rejected'),
  ];
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _CardHeading(
          'Recent Bookings',
          'Manage your latest rental requests',
        ),
        const SizedBox(height: 18),
        ...rows.map(
          (row) =>
              mobile ? _BookingMobile(row: row) : _BookingDesktop(row: row),
        ),
      ],
    ),
  );
}

class _BookingDesktop extends StatelessWidget {
  const _BookingDesktop({required this.row});
  final (String, String, String, String, String) row;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: FleetColors.line)),
    ),
    child: Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            row.$1,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: FleetColors.ink,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            row.$2,
            style: const TextStyle(fontSize: 12, color: FleetColors.muted),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            row.$3,
            style: const TextStyle(fontSize: 11, color: FleetColors.muted),
          ),
        ),
        Expanded(
          child: Text(
            row.$4,
            style: const TextStyle(fontSize: 12, color: FleetColors.ink),
          ),
        ),
        _StatusPill(row.$5),
      ],
    ),
  );
}

class _BookingMobile extends StatelessWidget {
  const _BookingMobile({required this.row});
  final (String, String, String, String, String) row;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: FleetColors.line)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                row.$1,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: FleetColors.ink,
                ),
              ),
            ),
            _StatusPill(row.$5),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          row.$2,
          style: const TextStyle(fontSize: 12, color: FleetColors.muted),
        ),
        const SizedBox(height: 5),
        Text(
          '${row.$3}  •  ${row.$4}',
          style: const TextStyle(fontSize: 11, color: FleetColors.muted),
        ),
      ],
    ),
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.value);
  final String value;
  @override
  Widget build(BuildContext context) {
    final color = value == 'Approved'
        ? const Color(0xFF15803D)
        : value == 'Pending'
        ? const Color(0xFFB45309)
        : const Color(0xFFB91C1C);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        value,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _CardHeading extends StatelessWidget {
  const _CardHeading(this.title, this.subtitle);
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: FleetColors.ink,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        subtitle,
        style: const TextStyle(color: FleetColors.muted, fontSize: 11),
      ),
    ],
  );
}

class _ChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = FleetColors.line
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final points = [
      Offset(0, size.height * .78),
      Offset(size.width * .18, size.height * .59),
      Offset(size.width * .37, size.height * .67),
      Offset(size.width * .55, size.height * .36),
      Offset(size.width * .73, size.height * .46),
      Offset(size.width, size.height * .16),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final mid = (points[i - 1].dx + points[i].dx) / 2;
      path.cubicTo(
        mid,
        points[i - 1].dy,
        mid,
        points[i].dy,
        points[i].dx,
        points[i].dy,
      );
    }
    final area = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          colors: [
            FleetColors.blue.withValues(alpha: .18),
            FleetColors.blue.withValues(alpha: .01),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = FleetColors.blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    for (final point in points) {
      canvas.drawCircle(point, 3.5, Paint()..color = Colors.white);
      canvas.drawCircle(
        point,
        3.5,
        Paint()
          ..color = FleetColors.blue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
