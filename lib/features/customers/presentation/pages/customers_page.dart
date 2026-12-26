import 'package:flutter/material.dart';

import '../../../shared/presentation/workspace_page.dart';

/// Customers feature screen. Presentation data is currently supplied by the UI preview.
class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key});

  @override
  Widget build(BuildContext context) => const WorkspacePage(section: WorkspaceSection.customers);
}
