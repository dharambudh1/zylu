import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/employee.dart';
import 'employee_avatar.dart';
import 'enum_labels.dart';
import 'sync_status_badge.dart';
import 'tenure_trophy_badge.dart';

/// Employee directory card. Active employees with > 5 years tenure render in
/// a crisp emerald-highlighted container with their Trophy badge.
class EmployeeCard extends StatelessWidget {
  const EmployeeCard({
    required this.employee,
    required this.onTap,
    this.onRetry,
    super.key,
  });

  final Employee employee;
  final VoidCallback onTap;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final highlighted = employee.isHighlighted && !employee.isDeleted;
    final bgColor = highlighted
        ? AppColors.highlightBgFor(b)
        : theme.colorScheme.surface;
    final borderColor = highlighted
        ? AppColors.highlightBorderFor(b)
        : theme.colorScheme.outline;
    final t = employee.tenure;
    final tenureText =
        '${t.years}${TrKeys.yearsShort.tr} ${t.months}${TrKeys.monthsShort.tr} ${t.days}${TrKeys.daysShort.tr}';
    final chipColor = highlighted
        ? AppColors.successFor(b)
        : theme.colorScheme.onSurfaceVariant;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 8),
          child: child,
        ),
      ),
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor, width: highlighted ? 1.5 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Hero(
                  tag: 'avatar-${employee.id}',
                  child: EmployeeAvatar(
                    initials: employee.initials,
                    photoUrl: employee.photoUrl,
                    isHighlighted: highlighted,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              employee.fullName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            employee.employeeCode,
                            style: AppTextStyles.codeBadge(
                              highlighted
                                  ? AppColors.successFor(b)
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${employee.designation} · ${employee.department}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          TenureTrophyBadge(tier: t.tier),
                          _Chip(
                            label: EnumLabels.status(employee.employmentStatus),
                            color: chipColor,
                          ),
                          _Chip(label: tenureText, color: chipColor),
                          if (employee.needsSync)
                            SyncStatusBadge(
                              status: employee.syncStatus,
                              nextRetryAt: employee.nextRetryAt,
                            ),
                          if (employee.needsSync && onRetry != null)
                            InkWell(
                              onTap: onRetry,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  HugeIcon(
                                    icon: HugeIcons.strokeRoundedRefresh,
                                    size: 12,
                                    color: AppColors.dangerFor(b),
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    TrKeys.retry.tr,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.dangerFor(b),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    height: TenureTrophyBadge.badgeHeight,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(100),
      border: Border.all(color: color.withValues(alpha: 0.35)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10.5,
            height: 1.0,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
