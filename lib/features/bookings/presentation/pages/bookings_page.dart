import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/fleet_theme.dart';
import '../../../auth/presentation/viewmodels/auth_view_model.dart';
import '../../../cars/data/repositories/supabase_cars_repository.dart';
import '../../../cars/domain/entities/car.dart';
import '../../../shared/presentation/admin_page_shell.dart';
import '../../../shared/widgets/admin_ui_components.dart';
import '../../data/repositories/supabase_bookings_repository.dart';
import '../../domain/entities/booking.dart';
import '../viewmodels/bookings_view_model.dart';
import 'add_booking_dialog.dart';

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  late final SupabaseClient _client;
  late final BookingsViewModel _viewModel;
  List<Booking> _bookings = const [];
  List<Car> _cars = const [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _client = Supabase.instance.client;
    _viewModel = BookingsViewModel(SupabaseBookingsRepository(_client));
    _load();
  }

  Future<void> _load() async {
    final user = AuthViewModel.currentUser;
    if (user == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<Object>([
        _viewModel.loadBookings(
          companyId: user.companyId,
          branchId: user.branchId,
        ),
        SupabaseCarsRepository(_client)
            .fetchCars(companyId: user.companyId, branchId: user.branchId),
      ]);
      if (!mounted) return;
      setState(() {
        _bookings = results[0] as List<Booking>;
        _cars = results[1] as List<Car>;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addBooking() async {
    final availableCars = _cars
        .where((car) => car.status == CarRentalStatus.available)
        .toList(growable: false);
    final values = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (_) => AddBookingDialog(availableCars: availableCars),
    );
    if (values == null || !mounted) return;
    final user = AuthViewModel.currentUser;
    final createdBy = _client.auth.currentUser?.id;
    if (user == null || createdBy == null) return;
    final carId = values['carId']! as String;
    final car = availableCars.firstWhere((candidate) => candidate.id == carId);
    try {
      await _viewModel.createBooking(
        companyId: user.companyId,
        branchId: user.branchId,
        createdBy: createdBy,
        customerName: values['customerName']! as String,
        customerPhone: values['customerPhone'] as String?,
        carId: carId,
        pickupAt: values['pickupAt']! as DateTime,
        rentalDays: values['rentalDays']! as int,
        rentalType: values['rentalType']! as CarDriverOption,
        isWeddingBooking: values['isWeddingBooking']! as bool,
        dailyRate: car.dailyRate,
      );
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking added successfully.')),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not add booking: $error')));
    }
  }

  @override
  Widget build(BuildContext context) => AdminPageShell(
    title: 'Bookings',
    subtitle: 'Create and review customer reservations for this branch.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: _addBooking,
            icon: const Icon(Icons.add),
            label: const Text('Add booking'),
          ),
        ),
        const SizedBox(height: 16),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(28),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null)
          AdminEmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'Could not load bookings',
            message: _error!,
          )
        else if (_bookings.isEmpty)
          AdminEmptyState(
            icon: Icons.event_note_outlined,
            title: 'No bookings yet',
            message: _cars.any((car) => car.status == CarRentalStatus.available)
                ? 'Add a customer booking to reserve an available car.'
                : 'Add an available car first, then create a booking for a customer.',
          )
        else
          ..._bookings.map((booking) => _BookingCard(booking: booking)),
      ],
    ),
  );
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 12),
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: FleetColors.line),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.customerName,
                  style: const TextStyle(
                    color: FleetColors.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _StatusLabel(status: booking.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${booking.code}${booking.customerPhone == null ? '' : '  ·  ${booking.customerPhone}'}',
            style: const TextStyle(color: FleetColors.muted, fontSize: 12),
          ),
          const Divider(height: 22),
          Wrap(
            spacing: 20,
            runSpacing: 12,
            children: [
              _BookingDetail(
                label: 'Vehicle',
                value:
                    '${booking.carName} · ${booking.carCategory} · ${booking.carPlate}',
              ),
              _BookingDetail(
                label: 'Pickup',
                value: _dateTime(booking.pickupAt),
              ),
              _BookingDetail(
                label: 'Duration',
                value:
                    '${booking.rentalDays} days · ends ${_dateTime(booking.rentalEndsAt)}',
              ),
              _BookingDetail(
                label: 'Service',
                value:
                    '${booking.isWeddingBooking ? 'Wedding' : 'Regular'} · ${booking.rentalType == CarDriverOption.withDriver ? 'With driver' : 'Without driver'}',
              ),
              _BookingDetail(
                label: 'Total',
                value:
                    '${booking.totalAmount} (daily rate ${booking.dailyRate})',
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _BookingDetail extends StatelessWidget {
  const _BookingDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 230,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: FleetColors.muted, fontSize: 11),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(color: FleetColors.ink, fontSize: 12),
        ),
      ],
    ),
  );
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFECFDF3),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      status,
      style: const TextStyle(
        color: Color(0xFF067647),
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

String _dateTime(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year} ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
