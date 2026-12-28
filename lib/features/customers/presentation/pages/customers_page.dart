import 'package:material_ui/material_ui.dart';

import '../../../shared/presentation/admin_page_shell.dart';
import '../../../shared/widgets/admin_ui_components.dart';
import '../viewmodels/customers_view_model.dart';

class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final customers = CustomersViewModel().customers;
    return AdminPageShell(
      title: 'Customers',
      subtitle: 'View and manage customer accounts.',
      child: customers.isEmpty
          ? const AdminEmptyState(
              icon: Icons.people_outline,
              title: 'No customers yet',
              message: 'Verified customer accounts will appear here after they register.',
            )
          : AdminDataTable(
              headers: const [
                'Customer',
                'Email',
                'Rentals',
                'Total spend',
                'Status',
              ],
              rows: customers
                  .map(
                    (customer) => [
                      customer.name,
                      customer.email,
                      customer.rentalCount,
                      customer.totalSpend,
                      customer.verificationStatus,
                    ],
                  )
                  .toList(),
            ),
    );
  }
}
