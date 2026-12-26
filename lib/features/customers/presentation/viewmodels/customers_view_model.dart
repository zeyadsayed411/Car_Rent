import '../../data/repositories/demo_customers_repository.dart';
import '../../domain/entities/customer.dart';
import '../../domain/repositories/customers_repository.dart';

class CustomersViewModel {
  CustomersViewModel({this._repository = const DemoCustomersRepository()});
  final CustomersRepository _repository;
  List<Customer> get customers => _repository.getCustomers();
}
