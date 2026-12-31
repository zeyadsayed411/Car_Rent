import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/fleet_theme.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/viewmodels/auth_view_model.dart';
import '../../../shared/presentation/admin_page_shell.dart';
import '../../data/repositories/supabase_cars_repository.dart';
import '../../domain/entities/car.dart';
import '../viewmodels/cars_view_model.dart';
import 'update_car_status_dialog.dart';

class CarDetailsPage extends StatefulWidget {
  const CarDetailsPage({required this.car, super.key});

  final Car car;

  @override
  State<CarDetailsPage> createState() => _CarDetailsPageState();
}

class _CarDetailsPageState extends State<CarDetailsPage> {
  late Car _car = widget.car;

  Future<void> _updateStatus() async {
    final user = AuthViewModel.currentUser;
    if (user == null) return;
    final values = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (_) => UpdateCarStatusDialog(
        car: _car,
        canSetMaintenance: user.role == AppRole.admin,
      ),
    );
    if (values == null || !mounted) return;
    try {
      final viewModel = CarsViewModel(
        SupabaseCarsRepository(Supabase.instance.client),
      );
      final updated = await viewModel.updateRentalStatus(
        carId: _car.id,
        companyId: user.companyId,
        branchId: user.branchId,
        status: values['status']! as CarRentalStatus,
        currentRenter: values['currentRenter'] as String?,
        rentalEndsAt: values['rentalEndsAt'] as DateTime?,
      );
      if (mounted) setState(() => _car = updated);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update status: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AdminPageShell(
    title: _car.name,
    subtitle: '${_car.category}  ·  ${_car.plate}',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_rounded),
          label: const Text('Back to cars'),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            final photo = _CarHeroPhoto(car: _car);
            final overview = _VehicleOverview(
              car: _car,
              onUpdateStatus:
                  AuthViewModel.currentUser?.role == AppRole.admin ||
                      (AuthViewModel.currentUser?.role == AppRole.employee &&
                          _car.status != CarRentalStatus.maintenance)
                  ? _updateStatus
                  : null,
            );
            if (!wide) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  photo,
                  const SizedBox(height: 16),
                  overview,
                  const SizedBox(height: 16),
                  _VehicleDetails(car: _car),
                  const SizedBox(height: 16),
                  _GpsDetails(car: _car),
                ],
              );
            }
            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: photo),
                    const SizedBox(width: 18),
                    Expanded(flex: 5, child: overview),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: _VehicleDetails(car: _car)),
                    const SizedBox(width: 18),
                    Expanded(flex: 5, child: _GpsDetails(car: _car)),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    ),
  );
}

class _CarHeroPhoto extends StatelessWidget {
  const _CarHeroPhoto({required this.car});

  final Car car;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: AspectRatio(
      aspectRatio: 16 / 9,
      child: car.imageUrl == null || car.imageUrl!.isEmpty
          ? const ColoredBox(
              color: Color(0xFFEAF1F5),
              child: Center(
                child: Icon(
                  Icons.directions_car_filled_outlined,
                  color: Color(0xFF8AA0AF),
                  size: 72,
                ),
              ),
            )
          : Image.network(
              car.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(
                color: Color(0xFFEAF1F5),
                child: Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: Color(0xFF8AA0AF),
                    size: 52,
                  ),
                ),
              ),
            ),
    ),
  );
}

class _VehicleOverview extends StatelessWidget {
  const _VehicleOverview({required this.car, this.onUpdateStatus});

  final Car car;
  final VoidCallback? onUpdateStatus;

  @override
  Widget build(BuildContext context) => _DetailsCard(
    title: 'Rental status',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                car.statusLabel,
                style: const TextStyle(
                  color: FleetColors.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Icon(
              car.status == CarRentalStatus.available
                  ? Icons.check_circle_outline
                  : car.status == CarRentalStatus.rented
                  ? Icons.key_outlined
                  : Icons.build_circle_outlined,
              color: FleetColors.blue,
              size: 24,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _DetailLine(label: 'Daily rate', value: '${car.dailyRate} / day'),
        if (car.status == CarRentalStatus.rented) ...[
          _DetailLine(label: 'Rented by', value: _value(car.currentRenter)),
          _DetailLine(label: 'Rental ends', value: _date(car.rentalEndsAt)),
          if (car.rentalEndsAt != null)
            _DetailLine(
              label: 'Days remaining',
              value:
                  '${car.rentalEndsAt!.difference(DateTime.now()).inDays.clamp(0, 9999)} days',
            ),
        ],
        if (onUpdateStatus != null) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: onUpdateStatus,
              icon: const Icon(Icons.edit_outlined),
              label: Text(
                car.status == CarRentalStatus.available
                    ? 'Rent / update status'
                    : 'Return / update status',
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

class _VehicleDetails extends StatelessWidget {
  const _VehicleDetails({required this.car});

  final Car car;

  @override
  Widget build(BuildContext context) => _DetailsCard(
    title: 'Vehicle details',
    child: Column(
      children: [
        _DetailLine(label: 'Vehicle type', value: car.category),
        _DetailLine(label: 'Plate number', value: car.plate),
        _DetailLine(label: 'Chassis number', value: _value(car.chassisNumber)),
        _DetailLine(
          label: 'Odometer',
          value: car.odometerKm == null ? 'Not set' : '${car.odometerKm} km',
        ),
        _DetailLine(
          label: 'Registration renewal',
          value: _date(car.registrationRenewal),
        ),
        _DetailLine(
          label: 'Maintenance',
          value: _value(car.maintenanceSummary),
        ),
        _DetailLine(
          label: 'Wedding service',
          value: car.isWeddingCar ? 'Yes' : 'No',
        ),
        _DetailLine(label: 'Driver option', value: car.driverOptionLabel),
      ],
    ),
  );
}

class _GpsDetails extends StatelessWidget {
  const _GpsDetails({required this.car});

  final Car car;

  @override
  Widget build(BuildContext context) => _DetailsCard(
    title: 'GPS location',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.location_on_outlined, color: FleetColors.blue),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                car.gpsLocationLabel ??
                    'Location will appear when GPS is linked',
                style: const TextStyle(color: FleetColors.ink, fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _DetailLine(
          label: 'Last updated',
          value: _dateTime(car.gpsLastUpdatedAt),
        ),
        const SizedBox(height: 6),
        const Text(
          'Live map tracking will be connected after the tracker model and platform are confirmed.',
          style: TextStyle(color: FleetColors.muted, fontSize: 11, height: 1.4),
        ),
      ],
    ),
  );
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: FleetColors.line),
    ),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: FleetColors.ink,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 13),
          child,
        ],
      ),
    ),
  );
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: FleetColors.muted, fontSize: 12),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: FleetColors.ink,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

String _value(String? value) =>
    value == null || value.trim().isEmpty ? 'Not set' : value;

String _date(DateTime? value) => value == null
    ? 'Not set'
    : '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';

String _dateTime(DateTime? value) => value == null
    ? 'No GPS update yet'
    : '${_date(value)} ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
