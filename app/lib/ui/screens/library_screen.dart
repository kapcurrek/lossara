import 'package:flutter/material.dart';

import 'empty_state_screen.dart';

/// Library route — intentional empty state until Phase 3 delivers the library.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyStateScreen(
      title: 'Library',
      message: 'Your albums, artists and playlists will live here.',
      icon: Icons.library_music_outlined,
    );
  }
}
