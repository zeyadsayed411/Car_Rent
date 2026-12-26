import 'package:flutter/material.dart';

import '../../../shared/presentation/workspace_page.dart';

/// Cars feature screen. Presentation data is currently supplied by the UI preview.
class CarsPage extends StatelessWidget {
  const CarsPage({super.key});

  @override
  Widget build(BuildContext context) => const WorkspacePage(section: WorkspaceSection.cars);
}
