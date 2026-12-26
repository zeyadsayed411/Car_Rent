import 'package:material_ui/material_ui.dart';

import '../../core/theme/fleet_theme.dart';

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: FleetColors.line),
          borderRadius: BorderRadius.circular(12),
        ),
        child: child,
      );
}
