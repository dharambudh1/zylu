import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/employee_enums.dart';

/// Uniform 24px tenure tier badge with a Trophy icon for active > 5 yr tiers.
class TenureTrophyBadge extends StatelessWidget {
  const TenureTrophyBadge({required this.tier, super.key});

  final TenureTier tier;
  static const double badgeHeight = 24;

  @override
  Widget build(BuildContext context) {
    if (tier == TenureTier.none) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final b = theme.brightness;
    final neutral = theme.colorScheme.onSurfaceVariant;
    final (labelKey, fg, bg) = switch (tier) {
      TenureTier.legend => (
        TrKeys.tierLegend,
        AppColors.ionioGold,
        AppColors.ionioGold.withValues(alpha: 0.14),
      ),
      TenureTier.pillar => (
        TrKeys.tierPillar,
        b == Brightness.dark
            ? const Color(0xFFE2E8F0)
            : const Color(0xFF475569),
        AppColors.silverTrophy.withValues(alpha: 0.14),
      ),
      TenureTier.veteran => (
        TrKeys.tierVeteran,
        AppColors.successFor(b),
        AppColors.successFor(b).withValues(alpha: 0.14),
      ),
      TenureTier.established => (
        TrKeys.tierEstablished,
        neutral,
        Colors.transparent,
      ),
      TenureTier.rising => (TrKeys.tierRising, neutral, Colors.transparent),
      TenureTier.none => (TrKeys.tierNone, neutral, Colors.transparent),
    };

    return Container(
      height: badgeHeight,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (tier.hasTrophy) ...<Widget>[
            HugeIcon(
              icon: HugeIcons.strokeRoundedChampion,
              color: fg,
              size: 12,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            labelKey.tr,
            style: TextStyle(
              color: fg,
              fontSize: 10.5,
              height: 1.0,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
