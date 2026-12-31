import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/car.dart';
import '../../domain/repositories/cars_repository.dart';

class SupabaseCarsRepository implements CarsRepository {
  SupabaseCarsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Car>> fetchCars({
    required String companyId,
    required String branchId,
  }) async {
    final rows = await _client
        .from('cars')
        .select()
        .eq('company_id', companyId)
        .eq('branch_id', branchId)
        .order('name');
    return rows.map(_fromRow).toList(growable: false);
  }

  @override
  Future<Car> createCar({
    required String companyId,
    required String branchId,
    required String name,
    required String category,
    required String plate,
    required num dailyRate,
    required String imageUrl,
    required String imagePublicId,
    required CarRentalStatus status,
    String? chassisNumber,
    int? odometerKm,
    DateTime? registrationRenewal,
    String? maintenanceSummary,
    required bool isWeddingCar,
    required CarDriverOption driverOption,
    String? currentRenter,
    DateTime? rentalEndsAt,
  }) async {
    final row = await _client
        .from('cars')
        .insert({
          'company_id': companyId,
          'branch_id': branchId,
          'name': name.trim(),
          'category': category.trim(),
          'plate': plate.trim(),
          'daily_rate': dailyRate,
          'image_url': imageUrl,
          'image_public_id': imagePublicId,
          'status': status.name,
          'chassis_number': _clean(chassisNumber),
          'odometer_km': odometerKm,
          'registration_renewal': registrationRenewal
              ?.toIso8601String()
              .split('T')
              .first,
          'maintenance_summary': _clean(maintenanceSummary),
          'is_wedding_car': isWeddingCar,
          'driver_option': driverOption.name,
          'current_renter': _clean(currentRenter),
          'rental_ends_at': rentalEndsAt?.toIso8601String(),
        })
        .select()
        .single();
    return _fromRow(row);
  }

  @override
  Future<Car> updateRentalStatus({
    required String carId,
    required String companyId,
    required String branchId,
    required CarRentalStatus status,
    String? currentRenter,
    DateTime? rentalEndsAt,
    int? rentalDays,
    num? rentalPaidAmount,
    String? rentalPaymentMethod,
    num? maintenanceCostAmount,
    int? maintenanceDays,
    String? maintenancePaymentMethod,
    String? maintenanceNote,
  }) async {
    final row = await _client
        .rpc(
          'update_car_rental_status',
          params: {
            'target_car_id': carId,
            'target_branch_id': branchId,
            'new_status': status.name,
            'new_current_renter': _clean(currentRenter),
            'new_rental_ends_at': rentalEndsAt?.toUtc().toIso8601String(),
            'new_rental_days': rentalDays,
            'rental_paid_amount': rentalPaidAmount,
            'rental_payment_method': rentalPaymentMethod,
            'maintenance_cost_amount': maintenanceCostAmount,
            'maintenance_days': maintenanceDays,
            'maintenance_payment_method': maintenancePaymentMethod,
            'maintenance_note': _clean(maintenanceNote),
          },
        )
        .single();
    return _fromRow(row);
  }

  static Car _fromRow(Map<String, dynamic> row) => Car(
    id: row['id'] as String,
    name: row['name'] as String,
    category: row['category'] as String,
    plate: row['plate'] as String,
    dailyRate: row['daily_rate'] as num,
    status: CarRentalStatus.values.firstWhere(
      (value) => value.name == row['status'],
      orElse: () => CarRentalStatus.available,
    ),
    imageUrl: row['image_url'] as String?,
    imagePublicId: row['image_public_id'] as String?,
    chassisNumber: row['chassis_number'] as String?,
    odometerKm: (row['odometer_km'] as num?)?.toInt(),
    registrationRenewal: DateTime.tryParse(
      row['registration_renewal'] as String? ?? '',
    ),
    maintenanceSummary: row['maintenance_summary'] as String?,
    isWeddingCar: row['is_wedding_car'] as bool? ?? false,
    driverOption: CarDriverOption.values.firstWhere(
      (value) => value.name == row['driver_option'],
      orElse: () => CarDriverOption.withoutDriver,
    ),
    currentRenter: row['current_renter'] as String?,
    rentalEndsAt: DateTime.tryParse(row['rental_ends_at'] as String? ?? ''),
  );

  static String? _clean(String? value) =>
      value == null || value.trim().isEmpty ? null : value.trim();
}
