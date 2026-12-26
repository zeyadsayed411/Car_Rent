import 'package:material_ui/material_ui.dart';

import '../../../shared/presentation/admin_page_shell.dart';
import '../../../shared/widgets/admin_ui_components.dart';
import '../viewmodels/bookings_view_model.dart';

/// Bookings feature screen. Presentation data is currently supplied by the UI preview.
class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bookings = BookingsViewModel().bookings;
    final mobile = MediaQuery.sizeOf(context).width < 600;
    return AdminPageShell(title: 'Bookings', subtitle: 'Review rental requests and manage reservations.', child: Column(children: [AdminToolbar(searchHint: 'Search bookings...', actionLabel: 'New booking'), const SizedBox(height: 14), if (mobile) ...bookings.map((booking) => AdminMobileRecord(title: booking.customer, details: '${booking.code} · ${booking.vehicle} · ${booking.period} · ${booking.total}', status: booking.status)) else AdminDataTable(headers: const ['Booking', 'Customer', 'Vehicle', 'Rental period', 'Total', 'Status'], rows: bookings.map((booking) => [booking.code, booking.customer, booking.vehicle, booking.period, booking.total, booking.status]).toList())]));
  }
}
