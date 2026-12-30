import '../../../cars/domain/entities/car.dart';
import '../../domain/entities/booking.dart';
import '../../domain/repositories/bookings_repository.dart';

class BookingsViewModel {
  BookingsViewModel(this._repository);

  final BookingsRepository _repository;

  Future<List<Booking>> loadBookings({
    required String companyId,
    required String branchId,
  }) => _repository.fetchBookings(companyId: companyId, branchId: branchId);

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
  }) => _repository.createBooking(
    companyId: companyId,
    branchId: branchId,
    createdBy: createdBy,
    customerName: customerName,
    customerPhone: customerPhone,
    carId: carId,
    pickupAt: pickupAt,
    rentalDays: rentalDays,
    rentalType: rentalType,
    isWeddingBooking: isWeddingBooking,
    dailyRate: dailyRate,
  );
}
