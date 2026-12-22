import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/sync_controller.dart';

/// Compact live auto-sync indicator replacing the manual refresh icon.
class AutoSyncStatusPill extends StatelessWidget {
  const AutoSyncStatusPill({required this.sync, super.key});

  final SyncController sync;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Obx(() {
      final syncing = sync.isSyncing.value;
      final online = sync.isOnline.value;
      final pending = sync.pendingCount.value;
      final hasError = sync.lastSyncError.value.isNotEmpty;
      final color = hasError
          ? AppColors.dangerFor(b)
          : (!online || pending > 0)
          ? AppColors.warningFor(b)
          : AppColors.successFor(b);
      final label = syncing
          ? TrKeys.statusSyncing.tr
          : hasError
          ? TrKeys.statusFailed.tr
          : !online
          ? TrKeys.netOffline.tr
          : pending > 0
          ? '$pending'
          : TrKeys.statusSynced.tr;

      return Padding(
        padding: const EdgeInsets.only(right: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (syncing)
                SizedBox(
                  width: 10,
                  height: 10,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.6,
                    color: color,
                  ),
                )
              else
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
