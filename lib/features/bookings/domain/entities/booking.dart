import '../../../cars/domain/entities/car.dart';

class Booking {
  const Booking({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.carId,
    required this.carName,
    required this.carCategory,
    required this.carPlate,
    required this.pickupAt,
    required this.rentalEndsAt,
    required this.rentalDays,
    required this.rentalType,
    required this.isWeddingBooking,
    required this.dailyRate,
    required this.totalAmount,
    required this.status,
  });

  final String id;
  final String customerName;
  final String? customerPhone;
  final String carId;
  final String carName;
  final String carCategory;
  final String carPlate;
  final DateTime pickupAt;
  final DateTime rentalEndsAt;
  final int rentalDays;
  final CarDriverOption rentalType;
  final bool isWeddingBooking;
  final num dailyRate;
  final num totalAmount;
  final String status;

  String get code =>
      id.length >= 8 ? 'BK-${id.substring(0, 8).toUpperCase()}' : 'BK-$id';
}
