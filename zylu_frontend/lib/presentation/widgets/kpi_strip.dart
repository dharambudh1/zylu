import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/employee_stats.dart';

/// Compact KPI strip showing Total, Active, 5+ Years, and Pending Sync counts.
class KpiStrip extends StatelessWidget {
  const KpiStrip({required this.stats, required this.pendingSync, super.key});

  final EmployeeStats stats;
  final int pendingSync;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Row(
      children: <Widget>[
        _KpiTile(label: TrKeys.total.tr, value: stats.total),
        const SizedBox(width: 8),
        _KpiTile(label: TrKeys.active.tr, value: stats.active),
        const SizedBox(width: 8),
        _KpiTile(
          label: TrKeys.fivePlusYears.tr,
          value: stats.highlighted,
          accent: AppColors.successFor(b),
        ),
        const SizedBox(width: 8),
        _KpiTile(
          label: TrKeys.pendingSync.tr,
          value: pendingSync,
          accent: pendingSync > 0 ? AppColors.warningFor(b) : null,
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({required this.label, required this.value, this.accent});

  final String label;
  final int value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = accent ?? theme.colorScheme.onSurface;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accent?.withValues(alpha: 0.45) ?? theme.colorScheme.outline,
          ),
        ),
        child: Column(
          children: <Widget>[
            Text(
              '$value',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
