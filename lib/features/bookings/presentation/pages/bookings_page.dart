import 'package:flutter/material.dart';

import '../../../shared/presentation/workspace_page.dart';

/// Bookings feature screen. Presentation data is currently supplied by the UI preview.
class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context) => const WorkspacePage(section: WorkspaceSection.bookings);
}
