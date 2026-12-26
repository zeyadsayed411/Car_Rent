import '../../data/repositories/demo_cars_repository.dart';
import '../../domain/entities/car.dart';
import '../../domain/repositories/cars_repository.dart';

/// UI-facing state for the cars screen. No persistence or network calls yet.
class CarsViewModel {
  CarsViewModel({this._repository = const DemoCarsRepository()});
  final CarsRepository _repository;
  List<Car> get cars => _repository.getCars();
}
