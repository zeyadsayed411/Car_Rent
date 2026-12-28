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
  bool _isSigningOut = false;

  Future<void> _signOut() async {
    setState(() => _isSigningOut = true);
    try {
      await AuthViewModel().signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(builder: (_) => const SignInPage()),
        (_) => false,
      );
    } on Object {
      if (mounted) {
        setState(() => _isSigningOut = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not log out. Please try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final mobile = constraints.maxWidth < Breakpoints.mobile;
      return Scaffold(
        appBar: AppBar(
          title: const Text('FleetOps'),
          actions: [
            IconButton(
              tooltip: 'Log out',
              onPressed: _isSigningOut ? null : _signOut,
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        bottomNavigationBar: mobile
            ? NavigationBar(
                selectedIndex: _selectedTab,
                onDestinationSelected: (index) =>
                    setState(() => _selectedTab = index),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.search),
                    label: 'Explore',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.event_note_outlined),
                    label: 'Bookings',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    label: 'Profile',
                  ),
                ],
              )
            : null,
        body: Row(
          children: [
            if (!mobile)
              NavigationRail(
                extended: constraints.maxWidth > 900,
                selectedIndex: _selectedTab,
                onDestinationSelected: (index) =>
                    setState(() => _selectedTab = index),
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.search),
                    label: Text('Explore'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.event_note_outlined),
                    label: Text('Bookings'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.person_outline),
                    label: Text('Profile'),
                  ),
                ],
              ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1040),
                  child: switch (_selectedTab) {
                    1 => _bookings(),
                    2 => _profile(),
                    _ => _explore(mobile),
                  },
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _explore(bool mobile) => ListView(
    padding: EdgeInsets.all(mobile ? 16 : 28),
    children: const [
      Text(
        'Find your next ride',
        style: TextStyle(
          color: FleetColors.ink,
          fontSize: 26,
          fontWeight: FontWeight.w700,
        ),
      ),
      SizedBox(height: 6),
      Text(
        'Available vehicles will appear here when the rental team adds them.',
        style: TextStyle(color: FleetColors.muted),
      ),
      SizedBox(height: 18),
      _EmptyStateCard(
        icon: Icons.directions_car_outlined,
        title: 'No cars available yet',
        message: 'There are no vehicles to book right now. Please check again later.',
      ),
    ],
  );

  Widget _bookings() => ListView(
    padding: EdgeInsets.all(22),
    children: [
      Text(
        'My bookings',
        style: TextStyle(
          color: FleetColors.ink,
          fontSize: 25,
          fontWeight: FontWeight.w700,
        ),
      ),
      SizedBox(height: 6),
      Text(
        'Your rental history will appear here.',
        style: TextStyle(color: FleetColors.muted),
      ),
      SizedBox(height: 18),
      _EmptyStateCard(
        icon: Icons.event_note_outlined,
        title: 'No bookings yet',
        message: 'Bookings you make will be listed here.',
      ),
    ],
  );

  Widget _profile() {
    final user = AuthViewModel.currentUser;
    final name = user?.name.trim();
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Text(
          'My profile',
          style: TextStyle(
            color: FleetColors.ink,
            fontSize: 25,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 18),
        SurfaceCard(
          child: Column(
            children: [
              const CircleAvatar(
                radius: 34,
                backgroundColor: Color(0xFFE0F2FE),
                child: Icon(Icons.person, color: FleetColors.blue, size: 32),
              ),
              const SizedBox(height: 12),
              Text(
                name == null || name.isEmpty ? 'Account profile' : name,
                style: const TextStyle(
                  color: FleetColors.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                user?.email ?? '',
                style: const TextStyle(color: FleetColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 16),
              const Text(
                'This is the email address connected to your account.',
                style: TextStyle(color: FleetColors.muted, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icon, color: FleetColors.blue, size: 34),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: FleetColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: const TextStyle(color: FleetColors.muted, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
