import 'package:flutter/material.dart';

import 'empty_state_screen.dart';

/// Home route — intentional empty state until Phase 3 delivers real albums.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyStateScreen(
      title: 'Home',
      message: 'Your recently added music will appear here.',
      icon: Icons.home_outlined,
    );
  }
}
