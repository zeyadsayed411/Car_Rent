import 'package:material_ui/material_ui.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/presentation/admin_page_shell.dart';
import '../../../../core/theme/fleet_theme.dart';
import '../../../../shared/widgets/surface_card.dart';

/// Settings feature screen. Controls are presentation-only in this UI phase.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => AdminPageShell(title: 'Settings', subtitle: 'Manage your workspace preferences.', child: Column(children: [SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Profile information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: FleetColors.ink)), const SizedBox(height: 5), const Text('Update your name and contact details.', style: TextStyle(color: FleetColors.muted, fontSize: 12)), const SizedBox(height: 18), const CircleAvatar(radius: 28, backgroundColor: Color(0xFFE0F2FE), child: Text('MV', style: TextStyle(color: FleetColors.blue, fontWeight: FontWeight.w700))), SizedBox(height: 16.h), const _SettingsField(label: 'Full name', value: 'Marcus Vance'), SizedBox(height: 12.h), const _SettingsField(label: 'Email address', value: 'marcus.vance@example.com'), SizedBox(height: 12.h), const _SettingsField(label: 'Role', value: 'Administrator'), SizedBox(height: 18.h), const Align(alignment: Alignment.centerRight, child: FilledButton(onPressed: null, child: Text('Save changes')))])), SizedBox(height: 14.h), const SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Notifications', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: FleetColors.ink)), SizedBox(height: 4), Text('Choose which updates you receive.', style: TextStyle(color: FleetColors.muted, fontSize: 12)), SwitchListTile(contentPadding: EdgeInsets.zero, title: Text('New booking requests'), subtitle: Text('Get notified when a customer requests a car.'), value: true, onChanged: null), SwitchListTile(contentPadding: EdgeInsets.zero, title: Text('Weekly activity summary'), subtitle: Text('Receive a summary of your fleet activity.'), value: false, onChanged: null)]))]));
}

class _SettingsField extends StatelessWidget { const _SettingsField({required this.label, required this.value}); final String label, value; @override Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: FleetColors.ink)), const SizedBox(height: 6), TextFormField(initialValue: value, decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()))]); }
