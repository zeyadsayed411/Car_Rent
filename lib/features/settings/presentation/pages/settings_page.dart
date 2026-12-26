import 'package:flutter/material.dart';

import '../../../shared/presentation/workspace_page.dart';

/// Settings feature screen. Controls are presentation-only in this UI phase.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const WorkspacePage(section: WorkspaceSection.settings);
}
