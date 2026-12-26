import 'package:material_ui/material_ui.dart';

import '../../../shared/presentation/admin_page_shell.dart';
import '../../../shared/widgets/admin_ui_components.dart';
import '../viewmodels/customers_view_model.dart';

/// Customers feature screen. Presentation data is currently supplied by the UI preview.
class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final customers = CustomersViewModel().customers;
    final mobile = MediaQuery.sizeOf(context).width < 600;
    return AdminPageShell(title: 'Customers', subtitle: 'View and manage verified customer accounts.', child: Column(children: [AdminToolbar(searchHint: 'Search customers...', actionLabel: 'Add customer'), const SizedBox(height: 18), if (mobile) ...customers.map((customer) => AdminMobileRecord(title: customer.name, details: '${customer.email} · ${customer.rentalCount} rentals · ${customer.totalSpend}', status: customer.verificationStatus)) else AdminDataTable(headers: const ['Customer', 'Email', 'Rentals', 'Total spend', 'Status'], rows: customers.map((customer) => [customer.name, customer.email, customer.rentalCount, customer.totalSpend, customer.verificationStatus]).toList())]));
  }
}
