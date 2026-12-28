import 'package:material_ui/material_ui.dart';

import '../../../shared/presentation/admin_page_shell.dart';
import '../../../shared/widgets/admin_ui_components.dart';
import '../viewmodels/bookings_view_model.dart';

class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bookings = BookingsViewModel().bookings;
    return AdminPageShell(
      title: 'Bookings',
      subtitle: 'Review rental requests and manage reservations.',
      child: bookings.isEmpty
          ? const AdminEmptyState(
              icon: Icons.event_note_outlined,
              title: 'No bookings yet',
              message: 'Customer reservations will appear here after the booking flow is connected.',
            )
          : AdminDataTable(
              headers: const [
                'Booking',
                'Customer',
                'Vehicle',
                'Rental period',
                'Total',
                'Status',
              ],
              rows: bookings
                  .map(
                    (booking) => [
                      booking.code,
                      booking.customer,
                      booking.vehicle,
                      booking.period,
                      booking.total,
                      booking.status,
                    ],
                  )
                  .toList(),
            ),
    );
  }
}
