import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Intentionally minimal placeholder home screen for the app shell.
///
/// No navigation, audio logic, API calls or feature UI — just the Lossara
/// wordmark and a short subtitle on a graphite background. Built entirely from
/// the Lossara design token layer.
class HomePlaceholderScreen extends StatelessWidget {
  const HomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Lossara', style: AppTypography.display),
            SizedBox(height: AppSpacing.sm),
            Text(
              'Your music, without compromise.',
              style: AppTypography.bodySub,
            ),
          ],
        ),
      ),
    );
  }
}
