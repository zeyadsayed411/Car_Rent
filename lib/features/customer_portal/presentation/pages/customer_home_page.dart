import 'package:material_ui/material_ui.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/fleet_theme.dart';
import '../../../../shared/widgets/surface_card.dart';
import '../../../auth/presentation/pages/sign_in_page.dart';
import '../../../auth/presentation/viewmodels/auth_view_model.dart';

class CustomerHomePage extends StatefulWidget {
  const CustomerHomePage({super.key});
  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
        final mobile = constraints.maxWidth < Breakpoints.mobile;
        return Scaffold(
          appBar: AppBar(title: const Text('FleetOps'), actions: [IconButton(tooltip: 'Notifications', onPressed: () {}, icon: const Icon(Icons.notifications_none)), IconButton(tooltip: 'Sign out', onPressed: () async { await AuthViewModel().signOut(); if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute<void>(builder: (_) => const SignInPage()), (_) => false); }, icon: const Icon(Icons.logout))]),
          bottomNavigationBar: mobile ? NavigationBar(selectedIndex: _selectedTab, onDestinationSelected: (index) => setState(() => _selectedTab = index), destinations: const [NavigationDestination(icon: Icon(Icons.search), label: 'Explore'), NavigationDestination(icon: Icon(Icons.event_note_outlined), label: 'Bookings'), NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile')]) : null,
          body: Row(children: [
            if (!mobile) NavigationRail(extended: constraints.maxWidth > 900, selectedIndex: _selectedTab, onDestinationSelected: (index) => setState(() => _selectedTab = index), destinations: const [NavigationRailDestination(icon: Icon(Icons.search), label: Text('Explore')), NavigationRailDestination(icon: Icon(Icons.event_note_outlined), label: Text('Bookings')), NavigationRailDestination(icon: Icon(Icons.person_outline), label: Text('Profile'))]),
            Expanded(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1040), child: _selectedTab == 0 ? _explore(context, mobile) : _selectedTab == 1 ? _bookings() : _profile()))),
          ]),
        );
      });

  Widget _explore(BuildContext context, bool mobile) => ListView(padding: EdgeInsets.all(mobile ? 16 : 28), children: [
        const Text('Find your next ride', style: TextStyle(color: FleetColors.ink, fontSize: 26, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6), const Text('Choose a car and pickup details for your trip.', style: TextStyle(color: FleetColors.muted)),
        const SizedBox(height: 18),
        SurfaceCard(child: Column(children: [const TextField(decoration: InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'City, airport, or car model', border: OutlineInputBorder())), const SizedBox(height: 12), Row(children: [Expanded(child: _SearchDetail(icon: Icons.calendar_today_outlined, title: 'Pickup', value: 'Select date')), const SizedBox(width: 10), Expanded(child: _SearchDetail(icon: Icons.event_available_outlined, title: 'Return', value: 'Select date'))]), const SizedBox(height: 12), SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.search), label: const Text('Search available cars')))])),
        const SizedBox(height: 22),
        const Text('Popular categories', style: TextStyle(color: FleetColors.ink, fontWeight: FontWeight.w700, fontSize: 16)), const SizedBox(height: 10),
        const SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [Chip(avatar: Icon(Icons.directions_car_outlined), label: Text('All cars')), SizedBox(width: 8), Chip(avatar: Icon(Icons.electric_car_outlined), label: Text('Electric')), SizedBox(width: 8), Chip(avatar: Icon(Icons.workspace_premium_outlined), label: Text('Luxury')), SizedBox(width: 8), Chip(avatar: Icon(Icons.airport_shuttle_outlined), label: Text('SUV'))])),
        const SizedBox(height: 20),
        const Row(children: [Expanded(child: Text('Recommended cars', style: TextStyle(color: FleetColors.ink, fontWeight: FontWeight.w700, fontSize: 16))), Text('See all', style: TextStyle(color: FleetColors.blue, fontSize: 12, fontWeight: FontWeight.w600))]),
        const SizedBox(height: 10),
        if (mobile) ...const [_CustomerCar(title: 'Tesla Model 3', category: 'Electric · Automatic · 5 seats', price: '\$89 / day', icon: Icons.electric_car), SizedBox(height: 12), _CustomerCar(title: 'BMW 5 Series', category: 'Luxury · Automatic · 5 seats', price: '\$125 / day', icon: Icons.directions_car), SizedBox(height: 12), _CustomerCar(title: 'Mercedes C-Class', category: 'Premium · Automatic · 5 seats', price: '\$110 / day', icon: Icons.directions_car_filled)] else const Row(children: [Expanded(child: _CustomerCar(title: 'Tesla Model 3', category: 'Electric · Automatic · 5 seats', price: '\$89 / day', icon: Icons.electric_car)), SizedBox(width: 12), Expanded(child: _CustomerCar(title: 'BMW 5 Series', category: 'Luxury · Automatic · 5 seats', price: '\$125 / day', icon: Icons.directions_car)), SizedBox(width: 12), Expanded(child: _CustomerCar(title: 'Mercedes C-Class', category: 'Premium · Automatic · 5 seats', price: '\$110 / day', icon: Icons.directions_car_filled))]),
      ]);

  Widget _bookings() => ListView(padding: const EdgeInsets.all(22), children: [const Text('My bookings', style: TextStyle(color: FleetColors.ink, fontSize: 25, fontWeight: FontWeight.w700)), const SizedBox(height: 6), const Text('Review your upcoming and past rentals.', style: TextStyle(color: FleetColors.muted)), const SizedBox(height: 18), const _BookingCard(title: 'Tesla Model 3', code: 'Booking #CR-1048', dates: 'May 12 – May 16, 2025', status: 'Upcoming', icon: Icons.electric_car), const SizedBox(height: 12), const _BookingCard(title: 'BMW 3 Series', code: 'Booking #CR-0982', dates: 'Apr 02 – Apr 05, 2025', status: 'Completed', icon: Icons.directions_car)]);

  Widget _profile() => ListView(padding: const EdgeInsets.all(22), children: [const Text('My profile', style: TextStyle(color: FleetColors.ink, fontSize: 25, fontWeight: FontWeight.w700)), const SizedBox(height: 18), SurfaceCard(child: Column(children: [const CircleAvatar(radius: 34, backgroundColor: Color(0xFFE0F2FE), child: Icon(Icons.person, color: FleetColors.blue, size: 32)), const SizedBox(height: 12), const Text('Customer name', style: TextStyle(color: FleetColors.ink, fontWeight: FontWeight.w700, fontSize: 16)), const Text('customer@example.com', style: TextStyle(color: FleetColors.muted, fontSize: 12)), const SizedBox(height: 18), const _ProfileOption(icon: Icons.person_outline, label: 'Personal information'), const Divider(height: 22), const _ProfileOption(icon: Icons.credit_card_outlined, label: 'Payment methods'), const Divider(height: 22), const _ProfileOption(icon: Icons.notifications_none, label: 'Notifications'), const Divider(height: 22), const _ProfileOption(icon: Icons.help_outline, label: 'Help and support')]))]);
}

class _SearchDetail extends StatelessWidget { const _SearchDetail({required this.icon, required this.title, required this.value}); final IconData icon; final String title, value; @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(border: Border.all(color: FleetColors.line), borderRadius: BorderRadius.circular(8)), child: Row(children: [Icon(icon, size: 17, color: FleetColors.blue), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: FleetColors.muted, fontSize: 10)), Text(value, style: const TextStyle(color: FleetColors.ink, fontWeight: FontWeight.w600, fontSize: 11))]))])); }

class _CustomerCar extends StatelessWidget { const _CustomerCar({required this.title, required this.category, required this.price, required this.icon}); final String title, category, price; final IconData icon; @override Widget build(BuildContext context) => SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(height: 126, width: double.infinity, decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(9)), child: Icon(icon, size: 50, color: const Color(0xFF94A3B8))), const SizedBox(height: 12), Text(title, style: const TextStyle(color: FleetColors.ink, fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text(category, style: const TextStyle(color: FleetColors.muted, fontSize: 11)), const SizedBox(height: 10), Row(children: [Expanded(child: Text(price, style: const TextStyle(color: FleetColors.blue, fontWeight: FontWeight.w700, fontSize: 12))), FilledButton(onPressed: () {}, child: const Text('Details'))])])); }

class _BookingCard extends StatelessWidget { const _BookingCard({required this.title, required this.code, required this.dates, required this.status, required this.icon}); final String title, code, dates, status; final IconData icon; @override Widget build(BuildContext context) => SurfaceCard(child: Row(children: [Icon(icon, color: FleetColors.blue, size: 28), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: FleetColors.ink)), Text(code, style: const TextStyle(fontSize: 11, color: FleetColors.muted)), const SizedBox(height: 4), Text(dates, style: const TextStyle(fontSize: 11, color: FleetColors.muted))])), Chip(label: Text(status))])); }

class _ProfileOption extends StatelessWidget { const _ProfileOption({required this.icon, required this.label}); final IconData icon; final String label; @override Widget build(BuildContext context) => Row(children: [Icon(icon, color: FleetColors.muted, size: 19), const SizedBox(width: 10), Expanded(child: Text(label, style: const TextStyle(color: FleetColors.ink, fontSize: 13))), const Icon(Icons.chevron_right, color: FleetColors.muted)]); }
