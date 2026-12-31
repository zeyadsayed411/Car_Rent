import '../../domain/entities/car.dart';
import '../../domain/repositories/cars_repository.dart';

class CarsViewModel {
  CarsViewModel(this._repository);

  final CarsRepository _repository;

  Future<List<Car>> loadCars({
    required String companyId,
    required String branchId,
  }) => _repository.fetchCars(companyId: companyId, branchId: branchId);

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
  }) => _repository.createCar(
    companyId: companyId,
    branchId: branchId,
    name: name,
    category: category,
    plate: plate,
    dailyRate: dailyRate,
    imageUrl: imageUrl,
    imagePublicId: imagePublicId,
    status: status,
    chassisNumber: chassisNumber,
    odometerKm: odometerKm,
    registrationRenewal: registrationRenewal,
    maintenanceSummary: maintenanceSummary,
    isWeddingCar: isWeddingCar,
    driverOption: driverOption,
    currentRenter: currentRenter,
    rentalEndsAt: rentalEndsAt,
  );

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
  }) => _repository.updateRentalStatus(
    carId: carId,
    companyId: companyId,
    branchId: branchId,
    status: status,
    currentRenter: currentRenter,
    rentalEndsAt: rentalEndsAt,
    rentalDays: rentalDays,
    rentalPaidAmount: rentalPaidAmount,
    rentalPaymentMethod: rentalPaymentMethod,
    maintenanceCostAmount: maintenanceCostAmount,
    maintenanceDays: maintenanceDays,
    maintenancePaymentMethod: maintenancePaymentMethod,
    maintenanceNote: maintenanceNote,
  );
}
