import 'package:alert_info/alert_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/employee.dart';
import 'app_alerts.dart';
import 'employee_avatar.dart';
import 'sync_status_badge.dart';
import 'tenure_trophy_badge.dart';

export 'employee_detail_info_card.dart';

/// Highlighted hero header for [EmployeeDetailScreen].
class EmployeeDetailHeader extends StatelessWidget {
  const EmployeeDetailHeader({required this.employee, super.key});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final highlighted = employee.isHighlighted && !employee.isDeleted;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.highlightBgFor(b)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlighted
              ? AppColors.highlightBorderFor(b)
              : theme.colorScheme.outline,
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: <Widget>[
          Hero(
            tag: 'avatar-${employee.id}',
            child: EmployeeAvatar(
              initials: employee.initials,
              photoUrl: employee.photoUrl,
              isHighlighted: highlighted,
              radius: 34,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            employee.fullName,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            '${employee.designation} · ${employee.department}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: <Widget>[
              TenureTrophyBadge(tier: employee.tenure.tier),
              SyncStatusBadge(
                status: employee.syncStatus,
                nextRetryAt: employee.nextRetryAt,
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: employee.id));
              AppAlerts.show(
                context,
                message: TrKeys.copied.tr,
                type: TypeInfo.success,
              );
            },
            child: Text(
              employee.id,
              style: AppTextStyles.codeBadge(
                theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
