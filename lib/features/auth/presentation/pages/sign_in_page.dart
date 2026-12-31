import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/locale_switcher.dart';
import '../../../../core/theme/fleet_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../viewmodels/auth_view_model.dart';
import 'change_password_page.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  AppRole _role = AppRole.admin;
  bool _isBusy = false;
  bool _obscurePassword = true;
  String? _error;
  final _loginController = TextEditingController();
  final _branchCodeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = AuthViewModel();

  @override
  void dispose() {
    _loginController.dispose();
    _branchCodeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final login = _loginController.text.trim();
    final branchCode = _branchCodeController.text.trim();
    final password = _passwordController.text;
    if (login.isEmpty) {
      setState(
        () => _error = _role == AppRole.admin
            ? 'Enter your email or username.'
            : 'Enter your username.',
      );
      return;
    }
    if (_role == AppRole.admin && branchCode.isEmpty) {
      setState(() => _error = 'Enter your branch code.');
      return;
    }
    if (password.isEmpty) {
      setState(() => _error = 'Enter your password.');
      return;
    }

    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      final user = _role == AppRole.admin
          ? await _auth.signInAdmin(
              login: login,
              branchCode: branchCode,
              password: password,
            )
          : await _auth.signInEmployee(username: login, password: password);
      if (!mounted) return;
      if (user.mustChangePassword) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute<void>(builder: (_) => const ChangePasswordPage()),
        );
      } else {
        Navigator.pushReplacementNamed(
          context,
          user.role == AppRole.admin ? '/dashboard' : '/cars',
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
    final mobile = MediaQuery.sizeOf(context).width < 600;
    final l10n = AppLocalizations.of(context);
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
                        l10n.brandHeadline,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 38.sp,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      Text(
                        l10n.brandDescription,
                        style: TextStyle(
                          color: const Color(0xFFCBD5E1),
                          fontSize: 15.sp,
                          height: 1.5,
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'FleetOps · Company Fleet Management',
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
                        const Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: LocaleSwitcher(),
                        ),
                        SizedBox(height: mobile ? 42.h : 0),
                        Text(
                          _role == AppRole.admin
                              ? l10n.adminSignIn
                              : l10n.employeeSignIn,
                          style: TextStyle(
                            fontSize: 30.sp,
                            fontWeight: FontWeight.w700,
                            color: FleetColors.ink,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          _role == AppRole.admin
                              ? l10n.adminSubtitle
                              : l10n.employeeSubtitle,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: FleetColors.muted,
                          ),
                        ),
                        SizedBox(height: 26.h),
                        Row(
                          children: [
                            Expanded(
                              child: _RoleOption(
                                title: l10n.admin,
                                subtitle: l10n.companyManager,
                                icon: Icons.admin_panel_settings_outlined,
                                selected: _role == AppRole.admin,
                                onTap: () => setState(() {
                                  _role = AppRole.admin;
                                  _error = null;
                                }),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _RoleOption(
                                title: l10n.employee,
                                subtitle: l10n.staffAccess,
                                icon: Icons.badge_outlined,
                                selected: _role == AppRole.employee,
                                onTap: () => setState(() {
                                  _role = AppRole.employee;
                                  _error = null;
                                }),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                        if (_role == AppRole.admin) ...[
                          _LoginField(
                            label: l10n.branchCode,
                            hint: l10n.enterBranchCode,
                            controller: _branchCodeController,
                            icon: Icons.account_tree_outlined,
                          ),
                          SizedBox(height: 14.h),
                        ],
                        _LoginField(
                          label: _role == AppRole.admin
                              ? l10n.emailOrUsername
                              : l10n.username,
                          hint: _role == AppRole.admin
                              ? 'name@company.com or username'
                              : l10n.enterUsername,
                          controller: _loginController,
                          icon: _role == AppRole.admin
                              ? Icons.alternate_email
                              : Icons.person_outline,
                        ),
                        SizedBox(height: 14.h),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          onSubmitted: (_) => _isBusy ? null : _submit(),
                          decoration: InputDecoration(
                            labelText: l10n.password,
                            hintText: l10n.enterPassword,
                            prefixIcon: const Icon(Icons.lock_outline),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword
                                  ? l10n.showPassword
                                  : l10n.hidePassword,
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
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
                        SizedBox(height: 20.h),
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
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _role == AppRole.admin
                                        ? l10n.signInToAdmin
                                        : l10n.signInAsEmployee,
                                  ),
                          ),
                        ),
                        SizedBox(height: 14.h),
                        Text(
                          _role == AppRole.admin
                              ? l10n.adminAccountsNote
                              : l10n.employeeAccountsNote,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: FleetColors.muted,
                            fontSize: 12,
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

class _LoginField extends StatelessWidget {
  const _LoginField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.icon,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final IconData icon;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      border: const OutlineInputBorder(),
    ),
  );
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        Icons.directions_car_filled_rounded,
        color: FleetColors.blue,
        size: 28.r,
      ),
      SizedBox(width: 10.w),
      Text(
        'FleetOps',
        style: TextStyle(
          color: FleetColors.ink,
          fontSize: 21.sp,
          fontWeight: FontWeight.w700,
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

  final String title;
  final String subtitle;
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
