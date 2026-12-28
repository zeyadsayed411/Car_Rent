import 'package:material_ui/material_ui.dart';

import '../../../core/theme/fleet_theme.dart';
import '../../../shared/widgets/surface_card.dart';

class AdminDataTable extends StatelessWidget {
  const AdminDataTable({required this.headers, required this.rows, super.key});

  final List<String> headers;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    final header = Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: FleetColors.line)),
      ),
      child: Row(
        children: headers
            .map(
              (label) => Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: FleetColors.muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .4,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
    final dataRows = rows.map(
      (row) => Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: FleetColors.line)),
        ),
        child: Row(
          children: row
              .map(
                (value) => Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: FleetColors.ink,
                      fontSize: 11,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
    return SurfaceCard(child: Column(children: [header, ...dataRows]));
  }
}

class AdminEmptyState extends StatelessWidget {
  const AdminEmptyState({
    required this.title,
    required this.message,
    required this.icon,
    super.key,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.all(28),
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
    ),
  );
}
