import '../../data/repositories/demo_bookings_repository.dart';
import '../../domain/entities/booking.dart';
import '../../domain/repositories/bookings_repository.dart';

class BookingsViewModel {
  BookingsViewModel({this._repository = const DemoBookingsRepository()});
  final BookingsRepository _repository;
  List<Booking> get bookings => _repository.getBookings();
}
