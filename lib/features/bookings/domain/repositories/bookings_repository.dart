import '../entities/booking.dart';
import '../../../cars/domain/entities/car.dart';

abstract interface class BookingsRepository {
  Future<List<Booking>> fetchBookings({
    required String companyId,
    required String branchId,
  });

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
  });
}
