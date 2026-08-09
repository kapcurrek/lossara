import 'package:flutter/material.dart';

import 'empty_state_screen.dart';

/// Settings route — intentional empty state until Phase 2 adds connection setup.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyStateScreen(
      title: 'Settings',
      message: 'Server connection and app preferences will appear here.',
      icon: Icons.settings_outlined,
    );
  }
}
