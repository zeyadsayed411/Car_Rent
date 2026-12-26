import '../../domain/entities/customer.dart';
import '../../domain/repositories/customers_repository.dart';

class DemoCustomersRepository implements CustomersRepository {
  const DemoCustomersRepository();
  @override
  List<Customer> getCustomers() => const [
        Customer(name: 'Olivia Rhye', email: 'olivia.rhye@example.com', verificationStatus: 'Verified', rentalCount: '12', totalSpend: '\$3,240'),
        Customer(name: 'Phoenix Baker', email: 'phoenix.baker@example.com', verificationStatus: 'Verified', rentalCount: '8', totalSpend: '\$2,180'),
        Customer(name: 'Lana Steiner', email: 'lana.steiner@example.com', verificationStatus: 'Pending', rentalCount: '3', totalSpend: '\$875'),
        Customer(name: 'Demi Wilkinson', email: 'demi.wilkinson@example.com', verificationStatus: 'Verified', rentalCount: '6', totalSpend: '\$1,620'),
      ];
}
