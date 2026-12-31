import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/fleet_theme.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/viewmodels/auth_view_model.dart';
import '../../../shared/presentation/admin_page_shell.dart';
import '../../../shared/widgets/admin_ui_components.dart';
import '../../data/repositories/supabase_cars_repository.dart';
import '../../data/services/cloudinary_image_uploader.dart';
import '../../domain/entities/car.dart';
import 'add_car_dialog.dart';
import '../viewmodels/cars_view_model.dart';

class CarsPage extends StatefulWidget {
  const CarsPage({this.cars, super.key});

  final List<Car>? cars;

  @override
  State<CarsPage> createState() => _CarsPageState();
}

class _CarsPageState extends State<CarsPage> {
  CarRentalStatus? _statusFilter;
  CarsViewModel? _viewModel;
  List<Car> _loadedCars = const [];
  bool _loading = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    if (widget.cars == null) {
      try {
        _viewModel = CarsViewModel(
          SupabaseCarsRepository(Supabase.instance.client),
        );
        _loadCars();
      } catch (error) {
        _loadError = error.toString();
      }
    }
  }

  Future<void> _loadCars() async {
    final user = AuthViewModel.currentUser;
    if (user == null) return;
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final result = await _viewModel!.loadCars(
        companyId: user.companyId,
        branchId: user.branchId,
      );
      if (mounted) setState(() => _loadedCars = result);
    } catch (error) {
      if (mounted) setState(() => _loadError = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addCar() async {
    if (AuthViewModel.currentUser?.role != AppRole.admin) return;
    final values = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (_) => const AddCarDialog(),
    );
    if (values == null || !mounted) return;
    final user = AuthViewModel.currentUser;
    if (user == null) return;
    try {
      final image = values['image']! as CloudinaryImageAsset;
      await _viewModel!.createCar(
        companyId: user.companyId,
        branchId: user.branchId,
        name: values['name']! as String,
        category: values['category']! as String,
        plate: values['plate']! as String,
        dailyRate: values['dailyRate']! as num,
        imageUrl: image.secureUrl,
        imagePublicId: image.publicId,
        status: values['status']! as CarRentalStatus,
        chassisNumber: values['chassisNumber'] as String?,
        odometerKm: values['odometerKm'] as int?,
        registrationRenewal: values['registrationRenewal'] as DateTime?,
        maintenanceSummary: values['maintenanceSummary'] as String?,
        isWeddingCar: values['isWeddingCar']! as bool,
        driverOption: values['driverOption']! as CarDriverOption,
        currentRenter: values['currentRenter'] as String?,
        rentalEndsAt: values['rentalEndsAt'] as DateTime?,
      );
      await _loadCars();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save the car: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final allCars = widget.cars ?? _loadedCars;
    final isAdmin = AuthViewModel.currentUser?.role == AppRole.admin;
    // Employees can see maintenance status, but the detail page does not give
    // them the maintenance record or a status action for those vehicles.
    final carsForUser = allCars;
    final cars = _statusFilter != null
        ? carsForUser.where((car) => car.status == _statusFilter).toList()
        : carsForUser;

    return AdminPageShell(
      title: 'Cars',
      subtitle: 'Fleet vehicles, rental availability and vehicle details.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isAdmin)
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _addCar,
                icon: const Icon(Icons.add),
                label: const Text('Add car'),
              ),
            ),
          if (isAdmin) const SizedBox(height: 14),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_loadError != null)
            AdminEmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Could not load cars',
              message: _loadError!,
            )
          else ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _StatusFilterChip(
                  label: 'All cars',
                  selected: _statusFilter == null,
                  onTap: () => setState(() => _statusFilter = null),
                ),
                for (final status
                    in isAdmin
                        ? CarRentalStatus.values
                        : const [
                            CarRentalStatus.available,
                            CarRentalStatus.rented,
                          ])
                  _StatusFilterChip(
                    label: _statusLabel(status),
                    selected: _statusFilter == status,
                    onTap: () => setState(() => _statusFilter = status),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            if (cars.isEmpty)
              AdminEmptyState(
                icon: Icons.directions_car_outlined,
                title: allCars.isEmpty
                    ? (isAdmin ? 'No vehicles yet' : 'No cars in this branch')
                    : 'No matching cars',
                message: allCars.isEmpty
                    ? (isAdmin
                          ? 'Add a vehicle to see its photo, rental status and fleet details here.'
                          : 'Cars assigned to this branch will appear here.')
                    : 'There are no vehicles with this rental status.',
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 1250
                      ? 4
                      : constraints.maxWidth >= 850
                      ? 3
                      : constraints.maxWidth >= 560
                      ? 2
                      : 1;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cars.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      mainAxisExtent: 286,
                    ),
                    itemBuilder: (context, index) => _CarCard(
                      car: cars[index],
                      onTap: () async {
                        await Navigator.pushNamed(
                          context,
                          '/cars/details',
                          arguments: cars[index],
                        );
                        if (mounted && widget.cars == null) await _loadCars();
                      },
                    ),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }
}

String _statusLabel(CarRentalStatus status) => switch (status) {
  CarRentalStatus.available => 'Available',
  CarRentalStatus.rented => 'Rented',
  CarRentalStatus.maintenance => 'Maintenance',
};

class _StatusFilterChip extends StatelessWidget {
  const _StatusFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onTap(),
    showCheckmark: false,
    selectedColor: const Color(0xFFDDEFF8),
    side: BorderSide(color: selected ? FleetColors.blue : FleetColors.line),
    labelStyle: TextStyle(
      color: selected ? FleetColors.blue : FleetColors.muted,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    ),
  );
}

class _CarCard extends StatelessWidget {
  const _CarCard({required this.car, required this.onTap});

  final Car car;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: FleetColors.line),
    ),
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                height: 154,
                width: double.infinity,
                child: _CarPhoto(imageUrl: car.imageUrl),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: _StatusBadge(status: car.status),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  car.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: FleetColors.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${car.category}  ·  ${car.plate}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: FleetColors.muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      car.isWeddingCar
                          ? Icons.celebration_outlined
                          : Icons.directions_car_outlined,
                      size: 15,
                      color: FleetColors.blue,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        car.isWeddingCar
                            ? 'Wedding car'
                            : car.driverOptionLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: FleetColors.muted,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 13,
                      color: FleetColors.muted,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _CarPhoto extends StatelessWidget {
  const _CarPhoto({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return const ColoredBox(
        color: Color(0xFFEAF1F5),
        child: Center(
          child: Icon(
            Icons.directions_car_filled_outlined,
            size: 54,
            color: Color(0xFF8AA0AF),
          ),
        ),
      );
    }
    return Image.network(
      imageUrl!,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const ColoredBox(
        color: Color(0xFFEAF1F5),
        child: Center(
          child: Icon(
            Icons.broken_image_outlined,
            size: 44,
            color: Color(0xFF8AA0AF),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final CarRentalStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, foreground, background) = switch (status) {
      CarRentalStatus.available => (
        'Available',
        const Color(0xFF067647),
        const Color(0xFFECFDF3),
      ),
      CarRentalStatus.rented => (
        'Rented',
        const Color(0xFFB54708),
        const Color(0xFFFFF4E5),
      ),
      CarRentalStatus.maintenance => (
        'Maintenance',
        const Color(0xFFB42318),
        const Color(0xFFFEF3F2),
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label,
          style: TextStyle(
            color: foreground,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
