import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/fleet_theme.dart';
import '../../../dashboard/presentation/dashboard_page.dart';
import '../../../customer_portal/presentation/pages/customer_home_page.dart';

enum SignInRole { admin, customer }

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  SignInRole _role = SignInRole.admin;
  bool _isSignUp = false;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < 600;
    return Scaffold(
      body: SafeArea(
        child: Row(children: [
          if (!mobile)
            Expanded(
              child: Container(
                color: FleetColors.navy,
                padding: EdgeInsets.all(52.r),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const _Brand(),
                  const Spacer(),
                  Icon(Icons.directions_car_filled_outlined, size: 72.r, color: const Color(0xFF38BDF8)),
                  SizedBox(height: 22.h),
                  Text('A smarter way to\nmanage your fleet.', style: TextStyle(color: Colors.white, fontSize: 38.sp, height: 1.15, fontWeight: FontWeight.w700)),
                  SizedBox(height: 14.h),
                  Text('Manage vehicles, bookings, and customers from one workspace.', style: TextStyle(color: const Color(0xFFCBD5E1), fontSize: 15.sp, height: 1.5)),
                  const Spacer(),
                  const Text('FleetOps · Car Rental Management', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                ]),
              ),
            ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: mobile ? 24.w : 64.w, vertical: 32.h),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (mobile) const _Brand(),
                    SizedBox(height: mobile ? 42.h : 0),
                    Text(_role == SignInRole.admin ? 'Admin sign in' : _isSignUp ? 'Create your account' : 'Customer sign in', style: TextStyle(fontSize: 30.sp, fontWeight: FontWeight.w700, color: FleetColors.ink)),
                    SizedBox(height: 8.h),
                    Text(_role == SignInRole.admin ? 'Access your moderator workspace and manage the fleet.' : _isSignUp ? 'Create a customer account to start booking cars.' : 'Sign in to browse cars and manage your rentals.', style: TextStyle(fontSize: 14.sp, color: FleetColors.muted)),
                    SizedBox(height: 28.h),
                    Text('Continue as', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: FleetColors.ink)),
                    SizedBox(height: 10.h),
                    Row(children: [
                      Expanded(child: _RoleOption(title: 'Admin', subtitle: 'Moderator access', icon: Icons.admin_panel_settings_outlined, selected: _role == SignInRole.admin, onTap: () => setState(() { _role = SignInRole.admin; _isSignUp = false; }))),
                      SizedBox(width: 12.w),
                      Expanded(child: _RoleOption(title: 'Customer', subtitle: 'Book a vehicle', icon: Icons.person_outline, selected: _role == SignInRole.customer, onTap: () => setState(() => _role = SignInRole.customer))),
                    ]),
                    SizedBox(height: 22.h),
                    if (_role == SignInRole.customer && _isSignUp) ...[
                      Text('Full name', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: FleetColors.ink)),
                      SizedBox(height: 7.h),
                      const TextField(textCapitalization: TextCapitalization.words, decoration: InputDecoration(hintText: 'Your full name', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder())),
                      SizedBox(height: 16.h),
                    ],
                    Text(_role == SignInRole.admin ? 'Work email' : 'Email address', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: FleetColors.ink)),
                    SizedBox(height: 7.h),
                    TextField(keyboardType: TextInputType.emailAddress, decoration: InputDecoration(hintText: _role == SignInRole.admin ? 'name@company.com' : 'you@example.com', prefixIcon: const Icon(Icons.mail_outline), border: const OutlineInputBorder())),
                    SizedBox(height: 16.h),
                    Text('Password', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: FleetColors.ink)),
                    SizedBox(height: 7.h),
                    const TextField(obscureText: true, decoration: InputDecoration(hintText: 'Enter your password', prefixIcon: Icon(Icons.lock_outline), suffixIcon: Icon(Icons.visibility_outlined), border: OutlineInputBorder())),
                    if (_role == SignInRole.customer && _isSignUp) ...[
                      SizedBox(height: 16.h),
                      Text('Confirm password', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: FleetColors.ink)),
                      SizedBox(height: 7.h),
                      const TextField(obscureText: true, decoration: InputDecoration(hintText: 'Re-enter your password', prefixIcon: Icon(Icons.lock_outline), border: OutlineInputBorder())),
                    ],
                    if (!_isSignUp) ...[
                      SizedBox(height: 12.h),
                      Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () {}, child: const Text('Forgot password?'))),
                    ],
                    SizedBox(height: 12.h),
                    SizedBox(width: double.infinity, height: 48.h, child: FilledButton(onPressed: () { Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => _role == SignInRole.admin ? const DashboardPage() : const CustomerHomePage())); }, child: Text(_role == SignInRole.admin ? 'Sign in to Admin' : _isSignUp ? 'Create customer account' : 'Sign in to Customer account'))),
                    if (_role == SignInRole.customer) ...[
                      SizedBox(height: 12.h),
                      Center(child: TextButton(onPressed: () => setState(() => _isSignUp = !_isSignUp), child: Text(_isSignUp ? 'Already have an account? Sign in' : 'New customer? Create an account'))),
                    ],
                    SizedBox(height: 18.h),
                    Center(child: Text(_role == SignInRole.admin ? 'Admin access is for authorized moderators. Admin accounts are provisioned by the workspace owner.' : 'Customer accounts are for browsing vehicles and managing personal rentals.', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: FleetColors.muted))),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 38, height: 38, decoration: BoxDecoration(color: FleetColors.blue, borderRadius: BorderRadius.circular(9)), child: const Icon(Icons.local_taxi, color: Colors.white)), const SizedBox(width: 11), const Text('FleetOps', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: FleetColors.ink))]);
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({required this.title, required this.subtitle, required this.icon, required this.selected, required this.onTap});
  final String title, subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(10), child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: selected ? const Color(0xFFF0F9FF) : Colors.white, border: Border.all(color: selected ? FleetColors.blue : FleetColors.line, width: selected ? 1.5 : 1), borderRadius: BorderRadius.circular(10)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: selected ? FleetColors.blue : FleetColors.muted, size: 20), const SizedBox(height: 10), Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: FleetColors.ink, fontSize: 13)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: FleetColors.muted, fontSize: 10))])));
}
