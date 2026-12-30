enum CarRentalStatus { available, rented, maintenance }

enum CarDriverOption { withoutDriver, withDriver, both }

class Car {
  const Car({
    required this.id,
    required this.name,
    required this.category,
    required this.plate,
    required this.dailyRate,
    required this.status,
    this.imageUrl,
    this.imagePublicId,
    this.chassisNumber,
    this.odometerKm,
    this.registrationRenewal,
    this.maintenanceSummary,
    this.isWeddingCar = false,
    this.driverOption = CarDriverOption.withoutDriver,
    this.currentRenter,
    this.rentalEndsAt,
    this.gpsLocationLabel,
    this.gpsLastUpdatedAt,
  });

  final String id;
  final String name;
  final String category;
  final String plate;
  final num dailyRate;
  final CarRentalStatus status;
  final String? imageUrl;
  final String? imagePublicId;
  final String? chassisNumber;
  final int? odometerKm;
  final DateTime? registrationRenewal;
  final String? maintenanceSummary;
  final bool isWeddingCar;
  final CarDriverOption driverOption;
  final String? currentRenter;
  final DateTime? rentalEndsAt;
  final String? gpsLocationLabel;
  final DateTime? gpsLastUpdatedAt;

  String get statusLabel => switch (status) {
    CarRentalStatus.available => 'Available',
    CarRentalStatus.rented => 'Rented',
    CarRentalStatus.maintenance => 'Maintenance',
  };

  String get driverOptionLabel => switch (driverOption) {
    CarDriverOption.withoutDriver => 'Without driver',
    CarDriverOption.withDriver => 'With driver',
    CarDriverOption.both => 'With or without driver',
  };
}
