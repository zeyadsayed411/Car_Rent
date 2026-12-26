import '../../domain/entities/car.dart';
import '../../domain/repositories/cars_repository.dart';

/// In-memory preview data. Replace this implementation with an API repository later.
class DemoCarsRepository implements CarsRepository {
  const DemoCarsRepository();

  @override
  List<Car> getCars() => const [
        Car(name: 'Tesla Model 3', category: 'Electric · 2024', plate: 'CA 4821', dailyRate: '\$89', availability: 'Available'),
        Car(name: 'BMW 5 Series', category: 'Luxury · 2023', plate: 'NY 1093', dailyRate: '\$125', availability: 'Rented'),
        Car(name: 'Mercedes C-Class', category: 'Luxury · 2024', plate: 'TX 7350', dailyRate: '\$110', availability: 'Available'),
        Car(name: 'Audi A4', category: 'Sedan · 2022', plate: 'FL 2408', dailyRate: '\$95', availability: 'Maintenance'),
      ];
}
