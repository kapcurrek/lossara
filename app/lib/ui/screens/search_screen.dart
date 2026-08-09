import 'package:flutter/material.dart';

import 'empty_state_screen.dart';

/// Search route — intentional empty state until Phase 3 delivers real search.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyStateScreen(
      title: 'Search',
      message: 'Search your library once a server is connected.',
      icon: Icons.search_outlined,
    );
  }
}
