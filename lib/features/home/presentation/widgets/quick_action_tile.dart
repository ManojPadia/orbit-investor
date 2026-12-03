import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/presentation/theme/app_theme.dart';

/// One quick action: an icon in a tinted circle above a short label (HOM-06).
/// Reused for all four actions; the label wraps to two lines at large text
/// sizes instead of overflowing.
class QuickActionTile extends StatelessWidget {
  const QuickActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            children: [
              Container(
                width: AppSizes.quickActionCircle,
                height: AppSizes.quickActionCircle,
                decoration: const BoxDecoration(
                  color: AppColors.cardTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.navy),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
