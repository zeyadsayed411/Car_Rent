import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/localization/locale_switcher.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/fleet_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/surface_card.dart';
import '../../auth/domain/entities/app_user.dart';
import '../../auth/presentation/viewmodels/auth_view_model.dart';
import '../../accounts/data/cash_transactions_repository.dart';
import '../../accounts/domain/entities/cash_transaction.dart';
import '../../bookings/data/repositories/supabase_bookings_repository.dart';
import '../../cars/data/repositories/supabase_cars_repository.dart';
import '../../cars/domain/entities/car.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final mobile = box.maxWidth < Breakpoints.mobile;
      final compact = box.maxWidth < Breakpoints.desktop;
      final isAdmin = AuthViewModel.currentUser?.role == AppRole.admin;
      final l10n = AppLocalizations.of(context);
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
                      3 => '/accounts',
                      4 => '/employees',
                      _ => '/dashboard',
                    }),
                destinations: [
                  NavigationDestination(
                    icon: Icon(Icons.grid_view_outlined),
                    label: l10n.dashboardTitle,
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.directions_car_outlined),
                    label: l10n.carsNav,
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.calendar_month_outlined),
                    label: l10n.bookingsNav,
                  ),
                  if (isAdmin)
                    NavigationDestination(
                      icon: Icon(Icons.account_balance_wallet_outlined),
                      label: l10n.accountsTitle,
                    ),
                  if (isAdmin)
                    NavigationDestination(
                      icon: Icon(Icons.people_outline),
                      label: l10n.employeesNav,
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
                              l10n.dashboardTitle,
                              style: TextStyle(
                                fontSize: (mobile ? 23 : 26).sp,
                                fontWeight: FontWeight.w700,
                                color: FleetColors.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.dashboardSubtitle,
                              style: TextStyle(color: FleetColors.muted),
                            ),
                            const SizedBox(height: 24),
                            const _DashboardMetrics(),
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
    final l10n = AppLocalizations.of(context);
    final name = AuthViewModel.currentUser?.name.trim();
    final accountName = name == null || name.isEmpty ? 'Administrator' : name;
    final isAdmin = AuthViewModel.currentUser?.role == AppRole.admin;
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
          if (isAdmin)
            _NavTile(
              icon: Icons.grid_view_outlined,
              label: l10n.dashboardTitle,
              selected: activeRoute == '/dashboard',
              compact: compact,
              onTap: () => _goToAdminRoute(context, '/dashboard'),
            ),
          _NavTile(
            icon: Icons.directions_car_outlined,
            label: l10n.carsNav,
            selected: activeRoute == '/cars',
            compact: compact,
            onTap: () => _goToAdminRoute(context, '/cars'),
          ),
          _NavTile(
            icon: Icons.calendar_month_outlined,
            label: l10n.bookingsNav,
            selected: activeRoute == '/bookings',
            compact: compact,
            onTap: () => _goToAdminRoute(context, '/bookings'),
          ),
          if (AuthViewModel.currentUser?.role == AppRole.admin)
            _NavTile(
              icon: Icons.account_balance_wallet_outlined,
              label: l10n.accountsTitle,
              selected: activeRoute == '/accounts',
              compact: compact,
              onTap: () => _goToAdminRoute(context, '/accounts'),
            ),
          if (AuthViewModel.currentUser?.role == AppRole.admin)
            _NavTile(
              icon: Icons.people_outline,
              label: l10n.employeesNav,
              selected: activeRoute == '/employees',
              compact: compact,
              onTap: () => _goToAdminRoute(context, '/employees'),
            ),
          const Spacer(),
          if (isAdmin && !compact)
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
          if (isAdmin)
            _NavTile(
              icon: Icons.settings_outlined,
              label: l10n.settingsNav,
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
                          Text(
                            isAdmin ? 'Administrator' : 'Employee',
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
          Text(
            AppLocalizations.of(context).overviewLabel,
            style: TextStyle(color: FleetColors.muted, fontSize: 13),
          ),
        const Spacer(),
        const LocaleSwitcher(),
      ],
    ),
  );
}

class _DashboardMetrics extends StatefulWidget {
  const _DashboardMetrics();
  @override
  State<_DashboardMetrics> createState() => _DashboardMetricsState();
}

class _DashboardMetricsState extends State<_DashboardMetrics> {
  late final Future<_DashboardData> _data = _load();

  Future<_DashboardData> _load() async {
    final user = AuthViewModel.currentUser!;
    final client = Supabase.instance.client;
    final cars = SupabaseCarsRepository(client)
        .fetchCars(companyId: user.companyId, branchId: user.branchId);
    final bookings = SupabaseBookingsRepository(client)
        .fetchBookings(companyId: user.companyId, branchId: user.branchId);
    final transactions = CashTransactionsRepository(client).fetch(
      companyId: user.companyId,
      branchId: user.branchId,
      from: DateTime(DateTime.now().year, DateTime.now().month),
    );
    final result = await Future.wait([cars, bookings, transactions]);
    final carRows = result[0] as List;
    final bookingRows = result[1] as List;
    final cashRows = result[2] as List<CashTransaction>;
    final now = DateTime.now();
    final active = bookingRows.where(
      (booking) =>
          booking.status == 'confirmed' && booking.rentalEndsAt.isAfter(now),
    );
    final incoming = cashRows
        .where((row) => row.type == 'income')
        .fold<num>(0, (sum, row) => sum + row.amount);
    final outgoing = cashRows
        .where((row) => row.type == 'expense')
        .fold<num>(0, (sum, row) => sum + row.amount);
    return _DashboardData(
      availableCars: carRows
          .where((car) => car.status == CarRentalStatus.available)
          .length,
      rentedCars: carRows
          .where((car) => car.status == CarRentalStatus.rented)
          .length,
      maintenanceCars: carRows
          .where((car) => car.status == CarRentalStatus.maintenance)
          .length,
      activeBookings: active.length,
      bookedValue: active.fold<num>(
        0,
        (sum, booking) => sum + booking.totalAmount,
      ),
      incoming: incoming,
      outgoing: outgoing,
      recent: cashRows.take(5).toList(growable: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<_DashboardData>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (snapshot.hasError) {
          return SurfaceCard(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text('${snapshot.error}'),
            ),
          );
        }
        final data = snapshot.data!;
        final items = [
          _DashboardMetric(
            l10n.availableCars,
            '${data.availableCars}',
            Icons.directions_car_outlined,
          ),
          _DashboardMetric(
            l10n.rentedCars,
            '${data.rentedCars}',
            Icons.key_outlined,
          ),
          _DashboardMetric(
            l10n.maintenanceCars,
            '${data.maintenanceCars}',
            Icons.build_outlined,
          ),
          _DashboardMetric(
            l10n.activeBookings,
            '${data.activeBookings}',
            Icons.calendar_month_outlined,
          ),
          _DashboardMetric(
            l10n.cashIn,
            _money(data.incoming),
            Icons.south_west,
            color: const Color(0xFF15803D),
          ),
          _DashboardMetric(
            l10n.cashOut,
            _money(data.outgoing),
            Icons.north_east,
            color: const Color(0xFFB91C1C),
          ),
          _DashboardMetric(
            l10n.expectedBookingValue,
            _money(data.bookedValue),
            Icons.receipt_long_outlined,
          ),
          _DashboardMetric(
            l10n.netCashFlow,
            _money(data.incoming - data.outgoing),
            Icons.account_balance_wallet_outlined,
          ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth > 950
                    ? 4
                    : constraints.maxWidth > 540
                    ? 2
                    : 1;
                return GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisExtent: cols == 1
                        ? 124
                        : cols == 2
                        ? 150
                        : 170,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: items.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return SurfaceCard(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(item.icon, color: item.color),
                            const SizedBox(height: 10),
                            Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: FleetColors.muted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              width: double.infinity,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  item.value,
                                  style: TextStyle(
                                    color: item.color,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 14),
            SurfaceCard(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.recentTransactions,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (data.recent.isEmpty)
                      Text(
                        l10n.noTransactions,
                        style: const TextStyle(color: FleetColors.muted),
                      )
                    else
                      ...data.recent.map(
                        (row) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            row.type == 'income'
                                ? Icons.south_west
                                : Icons.north_east,
                            color: row.type == 'income'
                                ? const Color(0xFF15803D)
                                : const Color(0xFFB91C1C),
                          ),
                          title: Text(
                            row.partyName?.isNotEmpty == true
                                ? row.partyName!
                                : row.category,
                          ),
                          subtitle: Text(
                            '${row.occurredAt.day}/${row.occurredAt.month}/${row.occurredAt.year}',
                          ),
                          trailing: Text(
                            '${row.type == 'income' ? '+' : '−'} ${_money(row.amount)}',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DashboardData {
  const _DashboardData({
    required this.availableCars,
    required this.rentedCars,
    required this.maintenanceCars,
    required this.activeBookings,
    required this.bookedValue,
    required this.incoming,
    required this.outgoing,
    required this.recent,
  });
  final int availableCars, rentedCars, maintenanceCars, activeBookings;
  final num bookedValue, incoming, outgoing;
  final List<CashTransaction> recent;
}

class _DashboardMetric {
  const _DashboardMetric(
    this.title,
    this.value,
    this.icon, {
    this.color = FleetColors.ink,
  });
  final String title, value;
  final IconData icon;
  final Color color;
}

String _money(num value) => '${value.toStringAsFixed(2)} EGP';
