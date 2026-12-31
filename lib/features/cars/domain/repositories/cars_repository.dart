import '../entities/car.dart';

abstract interface class CarsRepository {
  Future<List<Car>> fetchCars({
    required String companyId,
    required String branchId,
  });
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
  });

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
  });
}
