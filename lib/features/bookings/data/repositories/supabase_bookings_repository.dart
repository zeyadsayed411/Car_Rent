import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../cars/domain/entities/car.dart';
import '../../domain/entities/booking.dart';
import '../../domain/repositories/bookings_repository.dart';

class SupabaseBookingsRepository implements BookingsRepository {
  SupabaseBookingsRepository(this._client);

  final SupabaseClient _client;

  static const _bookingSelect = '*, cars(name, category, plate)';

  @override
  Future<List<Booking>> fetchBookings({
    required String companyId,
    required String branchId,
  }) async {
    final rows = await _client
        .from('bookings')
        .select(_bookingSelect)
        .eq('company_id', companyId)
        .eq('branch_id', branchId)
        .order('pickup_at', ascending: false);
    return rows.map(_fromRow).toList(growable: false);
  }

  @override
  Future<Booking> createBooking({
    required String companyId,
    required String branchId,
    required String createdBy,
    required String customerName,
    String? customerPhone,
    required String carId,
    required DateTime pickupAt,
    required int rentalDays,
    required CarDriverOption rentalType,
    required bool isWeddingBooking,
    required num dailyRate,
  }) async {
    final row = await _client
        .from('bookings')
        .insert({
          'company_id': companyId,
          'branch_id': branchId,
          'created_by': createdBy,
          'customer_name': customerName.trim(),
          'customer_phone': _clean(customerPhone),
          'car_id': carId,
          'pickup_at': pickupAt.toUtc().toIso8601String(),
          'rental_days': rentalDays,
          'rental_ends_at': pickupAt
              .add(Duration(days: rentalDays))
              .toUtc()
              .toIso8601String(),
          'rental_type': rentalType.name,
          'is_wedding_booking': isWeddingBooking,
          'daily_rate_snapshot': dailyRate,
          'total_amount': dailyRate * rentalDays,
        })
        .select(_bookingSelect)
        .single();
    return _fromRow(row);
  }

  static Booking _fromRow(Map<String, dynamic> row) {
    final car = row['cars'] as Map<String, dynamic>? ?? const {};
    return Booking(
      id: row['id'] as String,
      customerName: row['customer_name'] as String,
      customerPhone: row['customer_phone'] as String?,
      carId: row['car_id'] as String,
      carName: car['name'] as String? ?? 'Car',
      carCategory: car['category'] as String? ?? '',
      carPlate: car['plate'] as String? ?? '',
      pickupAt: DateTime.parse(row['pickup_at'] as String).toLocal(),
      rentalEndsAt: DateTime.parse(row['rental_ends_at'] as String).toLocal(),
      rentalDays: (row['rental_days'] as num).toInt(),
      rentalType: CarDriverOption.values.firstWhere(
        (value) => value.name == row['rental_type'],
        orElse: () => CarDriverOption.withoutDriver,
      ),
      isWeddingBooking: row['is_wedding_booking'] as bool? ?? false,
      dailyRate: row['daily_rate_snapshot'] as num,
      totalAmount: row['total_amount'] as num,
      status: row['status'] as String,
    );
  }

  static String? _clean(String? value) =>
      value == null || value.trim().isEmpty ? null : value.trim();
}
