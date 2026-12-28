import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/fleet_theme.dart';
import '../../../dashboard/presentation/dashboard_page.dart';
import '../../../customer_portal/presentation/pages/customer_home_page.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../viewmodels/auth_view_model.dart';

enum SignInRole { admin, customer }

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  SignInRole _role = SignInRole.admin;
  bool _isSignUp = false;
  bool _isBusy = false;
  bool _obscurePassword = true;
  bool _awaitingEmailConfirmation = false;
  String? _error;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _confirmationCodeController = TextEditingController();
  final _auth = AuthViewModel();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _confirmationCodeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final emailLooksValid = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
        .hasMatch(email);
    if (!emailLooksValid) {
      setState(() => _error = 'Enter a valid email address.');
      return;
    }
    if (password.length < 8) {
      setState(() => _error = 'Password must be at least 8 characters.');
      return;
    }
    if (_isSignUp && _nameController.text.trim().isEmpty) {
      setState(() => _error = 'Enter your full name.');
      return;
    }
    if (_isSignUp && _confirmController.text != password) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      final user = _isSignUp
          ? await _auth.signUpCustomer(
              name: _nameController.text,
              email: _emailController.text,
              password: _passwordController.text,
            )
          : await _auth.signIn(
              email: _emailController.text,
              password: _passwordController.text,
              role: _role == SignInRole.admin
                  ? AppRole.admin
                  : AppRole.customer,
            );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => user.role == AppRole.admin
              ? const DashboardPage()
              : const CustomerHomePage(),
        ),
      );
    } on EmailConfirmationRequired catch (pending) {
      if (mounted) {
        setState(() {
          _awaitingEmailConfirmation = true;
          _emailController.text = pending.email;
          _error = null;
        });
      }
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _verifyEmail() async {
    final code = _confirmationCodeController.text.trim();
    if (code.length != 6) {
      setState(() => _error = 'Enter the 6-digit code from your email.');
      return;
    }
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await _auth.verifyCustomerEmail(
        email: _emailController.text,
        token: code,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => CustomerHomePage()),
      );
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _resendConfirmation() async {
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await _auth.resendCustomerConfirmation(email: _emailController.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('A new confirmation code was sent.')),
        );
      }
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < 600;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (!mobile)
              Expanded(
                child: Container(
                  color: FleetColors.navy,
                  padding: EdgeInsets.all(52.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Brand(),
                      const Spacer(),
                      Icon(
                        Icons.directions_car_filled_outlined,
                        size: 72.r,
                        color: const Color(0xFF38BDF8),
                      ),
                      SizedBox(height: 22.h),
                      Text(
                        'A smarter way to\nmanage your fleet.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 38.sp,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      Text(
                        'Manage vehicles, bookings, and customers from one workspace.',
                        style: TextStyle(
                          color: const Color(0xFFCBD5E1),
                          fontSize: 15.sp,
                          height: 1.5,
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'FleetOps · Car Rental Management',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: mobile ? 24.w : 64.w,
                    vertical: 32.h,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (mobile) const _Brand(),
                        SizedBox(height: mobile ? 42.h : 0),
                        Text(
                          _role == SignInRole.admin
                              ? 'Admin sign in'
                              : _isSignUp
                              ? 'Create your account'
                              : 'Customer sign in',
                          style: TextStyle(
                            fontSize: 30.sp,
                            fontWeight: FontWeight.w700,
                            color: FleetColors.ink,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          _role == SignInRole.admin
                              ? 'Access your moderator workspace and manage the fleet.'
                              : _isSignUp
                              ? 'Create a customer account to start booking cars.'
                              : 'Sign in to browse cars and manage your rentals.',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: FleetColors.muted,
                          ),
                        ),
                        SizedBox(height: 28.h),
                        if (!_awaitingEmailConfirmation) ...[
                          Text(
                            'Continue as',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: FleetColors.ink,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Row(
                            children: [
                              Expanded(
                                child: _RoleOption(
                                  title: 'Admin',
                                  subtitle: 'Moderator access',
                                  icon: Icons.admin_panel_settings_outlined,
                                  selected: _role == SignInRole.admin,
                                  onTap: () => setState(() {
                                    _role = SignInRole.admin;
                                    _isSignUp = false;
                                  }),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: _RoleOption(
                                  title: 'Customer',
                                  subtitle: 'Book a vehicle',
                                  icon: Icons.person_outline,
                                  selected: _role == SignInRole.customer,
                                  onTap: () => setState(
                                    () => _role = SignInRole.customer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        SizedBox(height: 22.h),
                        if (_awaitingEmailConfirmation) ...[
                          Text(
                            'Check your email',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: FleetColors.ink,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            'Enter the 6-digit confirmation code sent to ${_emailController.text}.',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: FleetColors.muted,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          TextField(
                            controller: _confirmationCodeController,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            decoration: const InputDecoration(
                              labelText: 'Email confirmation code',
                              hintText: '000000',
                              prefixIcon: Icon(Icons.password_outlined),
                              border: OutlineInputBorder(),
                            ),
                          ),
                          if (_error != null) ...[
                            SizedBox(height: 8.h),
                            Text(
                              _error!,
                              style: const TextStyle(
                                color: Color(0xFFB91C1C),
                                fontSize: 12,
                              ),
                            ),
                          ],
                          SizedBox(height: 10.h),
                          SizedBox(
                            width: double.infinity,
                            height: 48.h,
                            child: FilledButton(
                              onPressed: _isBusy ? null : _verifyEmail,
                              child: _isBusy
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Verify email and continue'),
                            ),
                          ),
                          Center(
                            child: TextButton(
                              onPressed: _isBusy ? null : _resendConfirmation,
                              child: const Text('Resend code'),
                            ),
                          ),
                          Center(
                            child: TextButton(
                              onPressed: _isBusy
                                  ? null
                                  : () => setState(() {
                                      _awaitingEmailConfirmation = false;
                                      _isSignUp = false;
                                      _confirmationCodeController.clear();
                                      _error = null;
                                    }),
                              child: const Text('Back to sign in'),
                            ),
                          ),
                        ] else ...[
                          if (_role == SignInRole.customer && _isSignUp) ...[
                            Text(
                              'Full name',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: FleetColors.ink,
                              ),
                            ),
                            SizedBox(height: 7.h),
                            TextField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                hintText: 'Your full name',
                                prefixIcon: Icon(Icons.person_outline),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            SizedBox(height: 16.h),
                          ],
                          Text(
                            _role == SignInRole.admin
                                ? 'Work email'
                                : 'Email address',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: FleetColors.ink,
                            ),
                          ),
                          SizedBox(height: 7.h),
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: _role == SignInRole.admin
                                  ? 'name@company.com'
                                  : 'you@example.com',
                              prefixIcon: const Icon(Icons.mail_outline),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'Password',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: FleetColors.ink,
                            ),
                          ),
                          SizedBox(height: 7.h),
                          TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              hintText: 'Enter your password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                          if (_role == SignInRole.customer && _isSignUp) ...[
                            SizedBox(height: 16.h),
                            Text(
                              'Confirm password',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: FleetColors.ink,
                              ),
                            ),
                            SizedBox(height: 7.h),
                            TextField(
                              controller: _confirmController,
                              obscureText: true,
                              decoration: const InputDecoration(
                                hintText: 'Re-enter your password',
                                prefixIcon: Icon(Icons.lock_outline),
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                          if (!_isSignUp) ...[
                            SizedBox(height: 12.h),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {},
                                child: const Text('Forgot password?'),
                              ),
                            ),
                          ],
                          SizedBox(height: 12.h),
                          if (_error != null) ...[
                            SizedBox(height: 10.h),
                            Text(
                              _error!,
                              style: const TextStyle(
                                color: Color(0xFFB91C1C),
                                fontSize: 12,
                              ),
                            ),
                          ],
                          SizedBox(height: 10.h),
                          SizedBox(
                            width: double.infinity,
                            height: 48.h,
                            child: FilledButton(
                              onPressed: _isBusy ? null : _submit,
                              child: _isBusy
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      _role == SignInRole.admin
                                          ? 'Sign in to Admin'
                                          : _isSignUp
                                          ? 'Create customer account'
                                          : 'Sign in to Customer account',
                                    ),
                            ),
                          ),
                          if (_role == SignInRole.customer) ...[
                            SizedBox(height: 12.h),
                            Center(
                              child: TextButton(
                                onPressed: () =>
                                    setState(() => _isSignUp = !_isSignUp),
                                child: Text(
                                  _isSignUp
                                      ? 'Already have an account? Sign in'
                                      : 'New customer? Create an account',
                                ),
                              ),
                            ),
                          ],
                        ],
                        SizedBox(height: 18.h),
                        Center(
                          child: Text(
                            _awaitingEmailConfirmation
                                ? 'Email confirmation protects your account and is required before sign in.'
                                : _role == SignInRole.admin
                                ? 'Admin accounts are invitation-only. Ask the workspace owner to invite your email. Public sign-up cannot create an admin account.'
                                : 'Customer accounts are for browsing vehicles and managing personal rentals.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              color: FleetColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: FleetColors.blue,
          borderRadius: BorderRadius.circular(9),
        ),
        child: const Icon(Icons.local_taxi, color: Colors.white),
      ),
      const SizedBox(width: 11),
      const Text(
        'FleetOps',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: FleetColors.ink,
        ),
      ),
    ],
  );
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String title, subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFF0F9FF) : Colors.white,
        border: Border.all(
          color: selected ? FleetColors.blue : FleetColors.line,
          width: selected ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: selected ? FleetColors.blue : FleetColors.muted,
            size: 20,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: FleetColors.ink,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(color: FleetColors.muted, fontSize: 10),
          ),
        ],
      ),
    ),
  );
}
