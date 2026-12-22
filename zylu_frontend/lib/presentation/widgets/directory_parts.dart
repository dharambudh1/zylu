import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../../domain/entities/employee.dart';
import '../controllers/directory_controller.dart';
import '../controllers/sync_controller.dart';
import '../routes/app_routes.dart';
import 'directory_state_view.dart';
import 'employee_card.dart';

/// Clean minimalist section header with plain-language title and helper hint.
class DirectorySectionHeader extends StatelessWidget {
  const DirectorySectionHeader({
    required this.title,
    required this.hint,
    super.key,
  });

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hint,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11.5,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Alert banner shown above the directory for offline or expired-session states.
class DirectoryBanner extends StatelessWidget {
  const DirectoryBanner({
    required this.color,
    required this.text,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final Color color;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withValues(alpha: 0.4)),
    ),
    child: Row(
      children: <Widget>[
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (actionLabel != null && onAction != null) ...<Widget>[
          const SizedBox(width: 8),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel!,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ],
    ),
  );
}

/// Quick filter tab bar (`All`, `5+ Years`, `Active`, `Trash`).
class DirectoryQuickTabs extends StatelessWidget {
  const DirectoryQuickTabs({required this.controller, super.key});

  final DirectoryController controller;

  @override
  Widget build(BuildContext context) {
    final active = controller.activeQuickTab;
    final tabs = <(String, String)>[
      ('all', TrKeys.all.tr),
      ('5plus', TrKeys.fivePlusYears.tr),
      ('active', TrKeys.active.tr),
      ('trash', TrKeys.trash.tr),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: tabs.map((tab) {
          final (id, label) = tab;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              label: Text(label),
              selected: active == id,
              onSelected: (_) => controller.setQuickTab(id),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Paginated employee list body or empty-state message for [DirectoryScreen].
class DirectoryListBody extends StatelessWidget {
  const DirectoryListBody({
    required this.items,
    required this.hasMore,
    required this.isTrash,
    required this.dir,
    required this.sync,
    super.key,
  });

  final List<Employee> items;
  final bool hasMore;
  final bool isTrash;
  final DirectoryController dir;
  final SyncController sync;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return DirectoryStateView(
        isLoading: sync.isSyncing.value || dir.isLoading.value,
        errorMessage: sync.lastSyncError.value,
        isTrash: isTrash,
        onRetry: () => sync.syncNow(force: true),
      );
    }
    return Column(
      children: <Widget>[
        for (final emp in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: EmployeeCard(
              employee: emp,
              onTap: () => Get.toNamed<void>(AppRoutes.detail, arguments: emp),
              onRetry: emp.needsSync ? () => sync.retrySingle(emp.id) : null,
            ),
          ),
        if (hasMore)
          OutlinedButton(
            onPressed: dir.loadMore,
            child: Text(TrKeys.loadMore.tr),
          ),
      ],
    );
  }
}
