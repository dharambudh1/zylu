import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/employee_enums.dart';

/// Compact badge showing the offline sync state of an employee record.
class SyncStatusBadge extends StatelessWidget {
  const SyncStatusBadge({required this.status, this.nextRetryAt, super.key});

  final SyncStatus status;
  final DateTime? nextRetryAt;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final (label, color, icon) = switch (status) {
      SyncStatus.synced => (
        TrKeys.statusSynced.tr,
        AppColors.successFor(brightness),
        HugeIcons.strokeRoundedCheckmarkCircle02,
      ),
      SyncStatus.pending => (
        TrKeys.statusPending.tr,
        AppColors.warningFor(brightness),
        HugeIcons.strokeRoundedClock01,
      ),
      SyncStatus.syncing => (
        TrKeys.statusSyncing.tr,
        AppColors.info,
        HugeIcons.strokeRoundedRefresh,
      ),
      SyncStatus.failed => (
        _failedLabel(),
        AppColors.dangerFor(brightness),
        HugeIcons.strokeRoundedAlertCircle,
      ),
      SyncStatus.needsAttention => (
        TrKeys.statusAttention.tr,
        AppColors.dangerFor(brightness),
        HugeIcons.strokeRoundedAlert02,
      ),
    };

    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          HugeIcon(icon: icon, color: color, size: 12),
          const SizedBox(width: 4),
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

  String _failedLabel() {
    if (nextRetryAt == null) return TrKeys.statusFailed.tr;
    final diff = nextRetryAt!.difference(DateTime.now().toUtc()).inSeconds;
    if (diff <= 0) return TrKeys.statusFailed.tr;
    return '${TrKeys.retryIn.tr} ${diff}s';
  }
}
