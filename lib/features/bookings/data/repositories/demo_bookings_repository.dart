import '../../domain/entities/booking.dart';
import '../../domain/repositories/bookings_repository.dart';

class DemoBookingsRepository implements BookingsRepository {
  const DemoBookingsRepository();
  @override
  List<Booking> getBookings() => const [
        Booking(code: 'BK-2048', customer: 'Olivia Rhye', vehicle: 'BMW 5 Series', period: 'May 12 – May 16, 2025', total: '\$640.00', status: 'Approved'),
        Booking(code: 'BK-2047', customer: 'Phoenix Baker', vehicle: 'Mercedes C-Class', period: 'May 13 – May 18, 2025', total: '\$720.00', status: 'Pending'),
        Booking(code: 'BK-2046', customer: 'Lana Steiner', vehicle: 'Audi A4', period: 'May 14 – May 17, 2025', total: '\$555.00', status: 'Rejected'),
        Booking(code: 'BK-2045', customer: 'Demi Wilkinson', vehicle: 'Tesla Model 3', period: 'May 15 – May 20, 2025', total: '\$445.00', status: 'Pending'),
      ];
}
