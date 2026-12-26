import 'package:material_ui/material_ui.dart';

import '../../../core/theme/fleet_theme.dart';
import '../../../shared/widgets/surface_card.dart';

class AdminToolbar extends StatelessWidget {
  const AdminToolbar({required this.searchHint, required this.actionLabel, super.key});
  final String searchHint, actionLabel;
  @override
  Widget build(BuildContext context) { final mobile = MediaQuery.sizeOf(context).width < 600; return Wrap(spacing: 10, runSpacing: 10, children: [SizedBox(width: mobile ? double.infinity : 260, height: 42, child: TextField(decoration: InputDecoration(prefixIcon: const Icon(Icons.search, size: 19), hintText: searchHint, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: const BorderSide(color: FleetColors.line))))), OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.tune, size: 17), label: const Text('Filter')), if (!mobile) FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.add, size: 18), label: Text(actionLabel))]); }
}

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
            .map((label) => Expanded(
                  child: Text(
                    label.toUpperCase(),
                    style: const TextStyle(
                      color: FleetColors.muted,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .4,
                    ),
                  ),
                ))
            .toList(),
      ),
    );
    final dataRows = rows.map((row) => Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: FleetColors.line)),
          ),
          child: Row(
            children: row
                .map((value) => Expanded(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: FleetColors.ink, fontSize: 11),
                      ),
                    ))
                .toList(),
          ),
        ));
    return SurfaceCard(child: Column(children: [header, ...dataRows]));
  }
}

class AdminMobileRecord extends StatelessWidget {
  const AdminMobileRecord({required this.title, required this.details, required this.status, super.key});
  final String title, details, status;
  @override
  Widget build(BuildContext context) { final color = status == 'Approved' || status == 'Available' || status == 'Verified' ? const Color(0xFF15803D) : status == 'Rejected' ? const Color(0xFFB91C1C) : const Color(0xFFB45309); return Padding(padding: const EdgeInsets.only(bottom: 10), child: SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Expanded(child: Text(title, style: const TextStyle(color: FleetColors.ink, fontWeight: FontWeight.w700))), Text(status, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600))]), const SizedBox(height: 6), Text(details, style: const TextStyle(color: FleetColors.muted, fontSize: 12))]))); }
}
