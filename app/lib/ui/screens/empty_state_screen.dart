import 'package:flutter/material.dart';

import '../../theme/theme.dart';

/// Intentional empty state for a not-yet-implemented product screen.
///
/// Honest placeholder: it names the screen and states that content arrives in
/// a later phase — no fake music data, spinners or feature UI. Built entirely
/// from the Lossara design token layer.
class EmptyStateScreen extends StatelessWidget {
  const EmptyStateScreen({
    required this.title,
    required this.message,
    required this.icon,
    super.key,
  });

  /// Screen title, shown with the `h1` type token.
  final String title;

  /// Short, honest description of what this screen will hold later.
  final String message;

  /// Illustrative icon rendered above the title in a muted tone.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: AppSpacing.xxl, color: AppColors.textMuted),
              const SizedBox(height: AppSpacing.md),
              Text(title, style: AppTypography.h1, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                style: AppTypography.bodySub,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
