import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Displays employee photo URL with offline-safe initials fallback.
class EmployeeAvatar extends StatelessWidget {
  const EmployeeAvatar({
    required this.initials,
    required this.isHighlighted,
    this.photoUrl,
    this.radius = 22,
    super.key,
  });

  final String initials;
  final bool isHighlighted;
  final String? photoUrl;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final bg = isHighlighted
        ? AppColors.successFor(brightness).withValues(alpha: 0.18)
        : AppColors.ionioGold.withValues(alpha: 0.15);
    final fg = isHighlighted
        ? AppColors.successFor(brightness)
        : (brightness == Brightness.dark
              ? AppColors.ionioGold
              : AppColors.ionioInk);

    final fallback = CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      child: Text(
        initials,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.65,
        ),
      ),
    );

    if (photoUrl == null || photoUrl!.trim().isEmpty) return fallback;

    return ClipOval(
      child: Image.network(
        photoUrl!,
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
