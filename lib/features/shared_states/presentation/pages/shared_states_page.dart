import 'package:material_ui/material_ui.dart';

import '../../../shared/presentation/admin_page_shell.dart';
import '../../../../core/theme/fleet_theme.dart';
import '../../../../shared/widgets/surface_card.dart';

/// Shared feedback, loading, and empty state screen.
class SharedStatesPage extends StatelessWidget {
  const SharedStatesPage({super.key});

  @override
  Widget build(BuildContext context) => const AdminPageShell(
    title: 'Shared States',
    subtitle: 'Preview the common states used across the workspace.',
    child: Column(
      children: [
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Empty results',
                style: TextStyle(
                  color: FleetColors.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 16),
              Center(
                child: Column(
                  children: [
                    Icon(Icons.search_off, color: FleetColors.muted, size: 34),
                    SizedBox(height: 8),
                    Text(
                      'No cars found',
                      style: TextStyle(
                        color: FleetColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Try changing your search or filters.',
                      style: TextStyle(color: FleetColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Loading',
                style: TextStyle(
                  color: FleetColors.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 14),
              LinearProgressIndicator(value: .72),
              SizedBox(height: 12),
              LinearProgressIndicator(value: .54),
            ],
          ),
        ),
        SizedBox(height: 14),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Feedback',
                style: TextStyle(
                  color: FleetColors.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Car listing saved successfully.',
                style: TextStyle(color: Color(0xFF15803D)),
              ),
              SizedBox(height: 8),
              Text(
                'We could not save your changes.',
                style: TextStyle(color: Color(0xFFB91C1C)),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
