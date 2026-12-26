import '../entities/customer.dart';

abstract interface class CustomersRepository {
  List<Customer> getCustomers();
}
