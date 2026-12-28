import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/fleet_theme.dart';
import '../../../auth/presentation/pages/sign_in_page.dart';
import '../../../auth/presentation/viewmodels/auth_view_model.dart';
import '../../../shared/presentation/admin_page_shell.dart';
import '../../../../shared/widgets/surface_card.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isSigningOut = false;
  String? _signOutError;

  Future<void> _signOut() async {
    setState(() {
      _isSigningOut = true;
      _signOutError = null;
    });

    try {
      await AuthViewModel().signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(builder: (_) => const SignInPage()),
        (_) => false,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSigningOut = false;
          _signOutError = 'Could not log out. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AdminPageShell(
    title: 'Settings',
    subtitle: 'Manage your workspace preferences.',
    child: Column(
      children: [
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profile information',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: FleetColors.ink,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Update your name and contact details.',
                style: TextStyle(color: FleetColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 18),
              const CircleAvatar(
                radius: 28,
                backgroundColor: Color(0xFFE0F2FE),
                child: Text(
                  'MV',
                  style: TextStyle(
                    color: FleetColors.blue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              const _SettingsField(label: 'Full name', value: 'Marcus Vance'),
              SizedBox(height: 12.h),
              const _SettingsField(
                label: 'Email address',
                value: 'marcus.vance@example.com',
              ),
              SizedBox(height: 12.h),
              const _SettingsField(label: 'Role', value: 'Administrator'),
              SizedBox(height: 18.h),
              const Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: null,
                  child: Text('Save changes'),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        const SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notifications',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: FleetColors.ink,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Choose which updates you receive.',
                style: TextStyle(color: FleetColors.muted, fontSize: 12),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('New booking requests'),
                subtitle: Text('Get notified when a customer requests a car.'),
                value: true,
                onChanged: null,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Weekly activity summary'),
                subtitle: Text('Receive a summary of your fleet activity.'),
                value: false,
                onChanged: null,
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Account',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: FleetColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Sign out of your administrator account on this device.',
                style: TextStyle(color: FleetColors.muted, fontSize: 12),
              ),
              if (_signOutError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _signOutError!,
                  style: const TextStyle(
                    color: Color(0xFFB91C1C),
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: _isSigningOut ? null : _signOut,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB91C1C),
                  ),
                  icon: _isSigningOut
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.logout),
                  label: Text(_isSigningOut ? 'Logging out...' : 'Log out'),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SettingsField extends StatelessWidget {
  const _SettingsField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: FleetColors.ink,
        ),
      ),
      const SizedBox(height: 6),
      TextFormField(
        initialValue: value,
        decoration: const InputDecoration(
          isDense: true,
          border: OutlineInputBorder(),
        ),
      ),
    ],
  );
}
