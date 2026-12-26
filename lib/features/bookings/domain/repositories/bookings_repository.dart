import '../entities/booking.dart';

abstract interface class BookingsRepository {
  List<Booking> getBookings();
}
