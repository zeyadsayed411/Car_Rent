import 'package:flutter/material.dart';

import '../../../shared/presentation/workspace_page.dart';

/// Shared feedback, loading, and empty state screen.
class SharedStatesPage extends StatelessWidget {
  const SharedStatesPage({super.key});

  @override
  Widget build(BuildContext context) => const WorkspacePage(section: WorkspaceSection.states);
}
