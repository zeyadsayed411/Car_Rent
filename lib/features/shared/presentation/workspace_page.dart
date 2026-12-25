import 'package:flutter/material.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/fleet_theme.dart';
import '../../../shared/widgets/surface_card.dart';
import '../../dashboard/presentation/dashboard_page.dart';

enum WorkspaceSection { cars, bookings, customers, settings, states }

class WorkspacePage extends StatelessWidget {
  const WorkspacePage({required this.section, super.key});
  final WorkspaceSection section;

  String get title => switch (section) { WorkspaceSection.cars => 'Cars', WorkspaceSection.bookings => 'Bookings', WorkspaceSection.customers => 'Customers', WorkspaceSection.settings => 'Settings', WorkspaceSection.states => 'Shared States' };
  String get subtitle => switch (section) { WorkspaceSection.cars => 'Manage your fleet, pricing and availability.', WorkspaceSection.bookings => 'Review rental requests and manage reservations.', WorkspaceSection.customers => 'View and manage verified customer accounts.', WorkspaceSection.settings => 'Manage your workspace preferences.', WorkspaceSection.states => 'Preview common loading, empty, error and feedback states.' };

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final mobile = box.maxWidth < Breakpoints.mobile;
        final compact = box.maxWidth < Breakpoints.desktop;
        return Scaffold(
          drawer: mobile ? const Drawer(child: FleetSidebar(compact: false)) : null,
          bottomNavigationBar: mobile ? NavigationBar(onDestinationSelected: (index) { if (index == 0) { Navigator.popUntil(context, (route) => route.isFirst); return; } final next = switch (index) { 1 => WorkspaceSection.cars, 2 => WorkspaceSection.bookings, _ => WorkspaceSection.customers }; Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => WorkspacePage(section: next))); }, destinations: const [NavigationDestination(icon: Icon(Icons.grid_view_outlined), label: 'Home'), NavigationDestination(icon: Icon(Icons.directions_car_outlined), label: 'Cars'), NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'Bookings'), NavigationDestination(icon: Icon(Icons.people_outline), label: 'People')]) : null,
          body: Row(children: [if (!mobile) const FleetSidebar(compact: false), Expanded(child: SafeArea(child: Column(children: [FleetTopbar(mobile: mobile), Expanded(child: SingleChildScrollView(padding: EdgeInsets.all(mobile ? 16 : 28), child: _content(context, mobile)))])))]),
        );
      });

  Widget _content(BuildContext context, bool mobile) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: FleetColors.ink)),
        const SizedBox(height: 6), Text(subtitle, style: const TextStyle(color: FleetColors.muted)),
        const SizedBox(height: 22),
        switch (section) {
          WorkspaceSection.cars => _cars(mobile),
          WorkspaceSection.bookings => _bookings(mobile),
          WorkspaceSection.customers => _customers(mobile),
          WorkspaceSection.settings => _settings(mobile),
          WorkspaceSection.states => _states(mobile),
        },
      ]);

  Widget _toolbar(String placeholder, String action, {bool mobile = false}) => Wrap(spacing: 10, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [SizedBox(width: mobile ? double.infinity : 250, height: 42, child: TextField(decoration: InputDecoration(prefixIcon: const Icon(Icons.search, size: 19), hintText: placeholder, filled: true, fillColor: Colors.white, contentPadding: EdgeInsets.zero, border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: const BorderSide(color: FleetColors.line)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: const BorderSide(color: FleetColors.line))))), OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.tune, size: 17), label: const Text('Filter')), if (!mobile) FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.add, size: 18), label: Text(action))]);

  Widget _cars(bool mobile) {
    const cars = [('Tesla Model 3', 'Electric · 2024', 'CA 4821', '\$89', 'Available', Icons.electric_car), ('BMW 5 Series', 'Luxury · 2023', 'NY 1093', '\$125', 'Rented', Icons.directions_car), ('Mercedes C-Class', 'Luxury · 2024', 'TX 7350', '\$110', 'Available', Icons.directions_car_filled), ('Audi A4', 'Sedan · 2022', 'FL 2408', '\$95', 'Maintenance', Icons.directions_car)];
    return Column(children: [ _toolbar('Search cars...', 'Add car', mobile: mobile), const SizedBox(height: 18), if (mobile) ...cars.map((c) => Padding(padding: const EdgeInsets.only(bottom: 12), child: SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_VehicleVisual(icon: c.$6), const SizedBox(height: 12), Row(children: [Expanded(child: Text(c.$1, style: const TextStyle(fontWeight: FontWeight.w700, color: FleetColors.ink))), _StateTag(c.$5)]), const SizedBox(height: 4), Text('${c.$2}  ·  ${c.$3}', style: const TextStyle(color: FleetColors.muted, fontSize: 12)), const SizedBox(height: 12), Text('${c.$4} / day', style: const TextStyle(color: FleetColors.blue, fontWeight: FontWeight.w700))])))) else SurfaceCard(child: Column(children: [const _TableHeader(['VEHICLE', 'CATEGORY', 'PLATE', 'DAILY RATE', 'STATUS', '']), ...cars.map((c) => _TableRow(cells: [c.$1, c.$2, c.$3, '${c.$4} / day'], tag: c.$5, icon: c.$6))]))]);
  }

  Widget _bookings(bool mobile) {
    const data = [('BK-2048', 'Olivia Rhye', 'BMW 5 Series', 'May 12 – May 16, 2025', '\$640.00', 'Approved'), ('BK-2047', 'Phoenix Baker', 'Mercedes C-Class', 'May 13 – May 18, 2025', '\$720.00', 'Pending'), ('BK-2046', 'Lana Steiner', 'Audi A4', 'May 14 – May 17, 2025', '\$555.00', 'Rejected'), ('BK-2045', 'Demi Wilkinson', 'Tesla Model 3', 'May 15 – May 20, 2025', '\$445.00', 'Pending')];
    return Column(children: [_toolbar('Search bookings...', 'New booking', mobile: mobile), const SizedBox(height: 18), _FilterStrip(labels: const ['All bookings', 'Pending', 'Approved', 'Rejected']), const SizedBox(height: 12), if (mobile) ...data.map((b) => Padding(padding: const EdgeInsets.only(bottom: 10), child: SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Expanded(child: Text(b.$2, style: const TextStyle(fontWeight: FontWeight.w700, color: FleetColors.ink))), _StateTag(b.$6)]), const SizedBox(height: 6), Text('${b.$1}  ·  ${b.$3}', style: const TextStyle(color: FleetColors.muted, fontSize: 12)), const SizedBox(height: 5), Text(b.$4, style: const TextStyle(color: FleetColors.muted, fontSize: 12)), const SizedBox(height: 8), Text(b.$5, style: const TextStyle(color: FleetColors.ink, fontWeight: FontWeight.w600))]))) )else SurfaceCard(child: Column(children: [const _TableHeader(['BOOKING', 'CUSTOMER', 'VEHICLE', 'RENTAL PERIOD', 'TOTAL', 'STATUS']), ...data.map((b) => _TableRow(cells: [b.$1, b.$2, b.$3, b.$4, b.$5], tag: b.$6))]))]);
  }

  Widget _customers(bool mobile) {
    const people = [('Olivia Rhye', 'olivia.rhye@example.com', 'Verified', '12', '\$3,240'), ('Phoenix Baker', 'phoenix.baker@example.com', 'Verified', '8', '\$2,180'), ('Lana Steiner', 'lana.steiner@example.com', 'Pending', '3', '\$875'), ('Demi Wilkinson', 'demi.wilkinson@example.com', 'Verified', '6', '\$1,620')];
    return Column(children: [_toolbar('Search customers...', 'Add customer', mobile: mobile), const SizedBox(height: 18), if (mobile) ...people.map((p) => Padding(padding: const EdgeInsets.only(bottom: 10), child: SurfaceCard(child: Row(children: [CircleAvatar(backgroundColor: const Color(0xFFE0F2FE), child: Text(p.$1.split(' ').map((e) => e[0]).take(2).join(), style: const TextStyle(color: FleetColors.blue, fontSize: 12))), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(p.$1, style: const TextStyle(fontWeight: FontWeight.w700, color: FleetColors.ink)), Text(p.$2, style: const TextStyle(color: FleetColors.muted, fontSize: 11)), const SizedBox(height: 6), Text('${p.$4} rentals · ${p.$5}', style: const TextStyle(color: FleetColors.muted, fontSize: 11))])), _StateTag(p.$3)])))) else SurfaceCard(child: Column(children: [const _TableHeader(['CUSTOMER', 'EMAIL', 'RENTALS', 'TOTAL SPEND', 'STATUS', '']), ...people.map((p) => _TableRow(cells: [p.$1, p.$2, p.$4, p.$5], tag: p.$3))]))]);
  }

  Widget _settings(bool mobile) => Column(children: [if (!mobile) const _SettingsNav(), const SizedBox(height: 14), SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Profile information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: FleetColors.ink)), const SizedBox(height: 5), const Text('Update your name and contact details.', style: TextStyle(color: FleetColors.muted, fontSize: 12)), const SizedBox(height: 20), const CircleAvatar(radius: 28, backgroundColor: Color(0xFFE0F2FE), child: Text('MV', style: TextStyle(color: FleetColors.blue, fontWeight: FontWeight.w700))), const SizedBox(height: 16), _field('Full name', 'Marcus Vance'), const SizedBox(height: 12), _field('Email address', 'marcus.vance@example.com'), const SizedBox(height: 12), _field('Role', 'Administrator'), const SizedBox(height: 18), Align(alignment: Alignment.centerRight, child: FilledButton(onPressed: () {}, child: const Text('Save changes')))])), const SizedBox(height: 14), SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Notifications', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: FleetColors.ink)), const SizedBox(height: 4), const Text('Choose which updates you receive.', style: TextStyle(color: FleetColors.muted, fontSize: 12)), SwitchListTile(contentPadding: EdgeInsets.zero,title: const Text('New booking requests'),subtitle: const Text('Get notified when a customer requests a car.'),value: true,onChanged: (_) {}), SwitchListTile(contentPadding: EdgeInsets.zero,title: const Text('Weekly activity summary'),subtitle: const Text('Receive a summary of your fleet activity.'),value: false,onChanged: (_) {})]))]);

  Widget _states(bool mobile) => Column(children: [SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const _SectionHeading('Empty results', 'Shown when a list has no matching items.'), const SizedBox(height: 20), const Center(child: Column(children: [Icon(Icons.search_off, size: 36, color: Color(0xFF94A3B8)), SizedBox(height: 8), Text('No cars found', style: TextStyle(fontWeight: FontWeight.w600, color: FleetColors.ink)), Text('Try changing your search or filters.', style: TextStyle(color: FleetColors.muted, fontSize: 12))])), const SizedBox(height: 14), Center(child: OutlinedButton(onPressed: () {}, child: const Text('Clear filters')))])), const SizedBox(height: 14), SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const _SectionHeading('Loading', 'Skeleton placeholders while content loads.'), const SizedBox(height: 14), ...List.generate(3, (_) => const Padding(padding: EdgeInsets.symmetric(vertical: 7), child: LinearProgressIndicator(value: .72, minHeight: 9, backgroundColor: FleetColors.line, color: Color(0xFFCBD5E1))))])), const SizedBox(height: 14), SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const _SectionHeading('Feedback messages', 'Examples of success and error notices.'), const SizedBox(height: 14), const _MessageBox(icon: Icons.check_circle_outline, text: 'Car listing saved successfully.', color: Color(0xFF15803D), fill: Color(0xFFF0FDF4)), const SizedBox(height: 10), const _MessageBox(icon: Icons.error_outline, text: 'We couldn’t save your changes. Please try again.', color: Color(0xFFB91C1C), fill: Color(0xFFFEF2F2))]))]);

  Widget _field(String label, String value) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 12, color: FleetColors.ink, fontWeight: FontWeight.w600)), const SizedBox(height: 6), TextFormField(initialValue: value, decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()))]);
}

class _VehicleVisual extends StatelessWidget {
  const _VehicleVisual({required this.icon});
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(height: 96, width: double.infinity, decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)), child: Icon(icon, size: 46, color: const Color(0xFF94A3B8)));
}

class _TableHeader extends StatelessWidget {
  const _TableHeader(this.labels);
  final List<String> labels;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 12), decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: FleetColors.line))), child: Row(children: labels.map((label) => Expanded(child: Text(label, style: const TextStyle(color: FleetColors.muted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: .5)))).toList()));
}

class _TableRow extends StatelessWidget {
  const _TableRow({required this.cells, required this.tag, this.icon});
  final List<String> cells;
  final String tag;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 14), decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: FleetColors.line))), child: Row(children: [...cells.map((cell) => Expanded(child: Text(cell, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: FleetColors.ink, fontSize: 11)))), Expanded(child: Align(alignment: Alignment.centerLeft, child: _StateTag(tag))), const SizedBox(width: 18, child: Icon(Icons.more_horiz, size: 17, color: FleetColors.muted))]));
}

class _StateTag extends StatelessWidget {
  const _StateTag(this.label);
  final String label;
  @override
  Widget build(BuildContext context) { final color = label == 'Available' || label == 'Approved' || label == 'Verified' ? const Color(0xFF15803D) : label == 'Pending' ? const Color(0xFFB45309) : label == 'Rejected' ? const Color(0xFFB91C1C) : const Color(0xFF64748B); return Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: color.withOpacity(.10), borderRadius: BorderRadius.circular(20)), child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 10))); }
}

class _FilterStrip extends StatelessWidget {
  const _FilterStrip({required this.labels});
  final List<String> labels;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: labels.indexed.map((item) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(item.$2), selected: item.$1 == 0, onSelected: (_) {}))).toList()));
}

class _SettingsNav extends StatelessWidget {
  const _SettingsNav();
  @override
  Widget build(BuildContext context) => const SurfaceCard(child: Row(children: [Icon(Icons.person_outline, size: 18, color: FleetColors.blue), SizedBox(width: 8), Text('Profile', style: TextStyle(color: FleetColors.blue, fontWeight: FontWeight.w600)), SizedBox(width: 24), Icon(Icons.notifications_none, size: 18, color: FleetColors.muted), SizedBox(width: 8), Text('Notifications', style: TextStyle(color: FleetColors.muted)), SizedBox(width: 24), Icon(Icons.shield_outlined, size: 18, color: FleetColors.muted), SizedBox(width: 8), Text('Security', style: TextStyle(color: FleetColors.muted))]));
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.title, this.subtitle);
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: FleetColors.ink, fontSize: 15, fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: FleetColors.muted, fontSize: 11))]);
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({required this.icon, required this.text, required this.color, required this.fill});
  final IconData icon;
  final String text;
  final Color color, fill;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(8)), child: Row(children: [Icon(icon, size: 18, color: color), const SizedBox(width: 9), Expanded(child: Text(text, style: TextStyle(color: color, fontSize: 12)))]));
}
