import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'ui/home_placeholder_screen.dart';

/// Root Lossara application shell.
class LossaraApp extends StatelessWidget {
  const LossaraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lossara',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const HomePlaceholderScreen(),
    );
  }
}
