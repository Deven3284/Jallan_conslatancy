import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Premium floating card with soft shadow and optional accent top-bar.
class PremiumCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? accentColor;
  final double? borderRadius;
  final VoidCallback? onTap;

  const PremiumCard({
    super.key,
    required this.child,
    this.padding,
    this.accentColor,
    this.borderRadius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? AppRadius.card;
    final borderRad = BorderRadius.circular(radius);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: borderRad,
        boxShadow: AppShadows.card,
      ),
      child: ClipRRect(
        borderRadius: borderRad,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: borderRad,
            splashColor: AppColors.primary.withValues(alpha: 0.04),
            highlightColor: AppColors.primary.withValues(alpha: 0.03),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (accentColor != null)
                  Container(height: 4, color: accentColor),
                Padding(
                  padding: padding ??
                      const EdgeInsets.all(16),
                  child: child,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
