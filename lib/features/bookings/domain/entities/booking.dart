class Booking {
  const Booking({
    required this.code,
    required this.customer,
    required this.vehicle,
    required this.period,
    required this.total,
    required this.status,
  });
  final String code, customer, vehicle, period, total, status;
}
