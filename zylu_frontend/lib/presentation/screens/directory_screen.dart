import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/auth_controller.dart';
import '../controllers/directory_controller.dart';
import '../controllers/sync_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/auto_sync_status_pill.dart';
import '../widgets/directory_parts.dart';
import '../widgets/directory_search_field.dart';
import '../widgets/filter_sort_sheet.dart';
import '../widgets/kpi_strip.dart';
import '../widgets/network_simulator_bar.dart';

/// Main Employee Directory screen with KPI strip, sync simulator, debounced
/// search, quick tabs (incl. 5+ Years & Trash), pagination & CRUD entry.
class DirectoryScreen extends StatelessWidget {
  const DirectoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dir = Get.find<DirectoryController>();
    final sync = Get.find<SyncController>();
    final theme = Theme.of(context);
    final b = theme.brightness;

    return Scaffold(
      appBar: AppBar(
        title: Text(TrKeys.directory.tr),
        actions: <Widget>[
          AutoSyncStatusPill(sync: sync),
          IconButton(
            tooltip: TrKeys.settings.tr,
            onPressed: () => Get.toNamed<void>(AppRoutes.settings),
            icon: HugeIcon(
              icon: HugeIcons.strokeRoundedSettings01,
              color: theme.colorScheme.onSurface,
              size: 20,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed<void>(AppRoutes.form),
        icon: HugeIcon(
          icon: HugeIcons.strokeRoundedUserAdd01,
          color: theme.colorScheme.onPrimary,
          size: 18,
        ),
        label: Text(TrKeys.addEmployee.tr),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Obx(
              () => sync.isSyncing.value || dir.isLoading.value
                  ? const LinearProgressIndicator(minHeight: 2)
                  : const SizedBox(height: 2),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await sync.syncNow(force: true);
                  await dir.reload();
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
                  children: <Widget>[
                    Obx(
                      () => sync.sessionExpired.value
                          ? DirectoryBanner(
                              color: AppColors.dangerFor(b),
                              text: TrKeys.sessionExpired.tr,
                              actionLabel: TrKeys.login.tr,
                              onAction: () =>
                                  Get.find<AuthController>().signOut(),
                            )
                          : const SizedBox.shrink(),
                    ),
                    Obx(
                      () => sync.isOnline.value
                          ? const SizedBox.shrink()
                          : DirectoryBanner(
                              color: AppColors.warningFor(b),
                              text: TrKeys.offlineBanner.tr,
                            ),
                    ),
                    DirectorySectionHeader(
                      title: TrKeys.connectionModeLabel.tr,
                      hint: TrKeys.connectionModeHint.tr,
                    ),
                    Obx(
                      () => NetworkSimulatorBar(
                        currentMode: sync.networkMode.value,
                        onSelect: sync.setNetworkMode,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Obx(
                      () => KpiStrip(
                        stats: dir.stats.value,
                        pendingSync: sync.pendingCount.value,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: DirectorySearchField(
                            hintText: TrKeys.searchHint.tr,
                            onChanged: (val) => dir.searchQuery.value = val,
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: IconButton.outlined(
                            tooltip: TrKeys.filters.tr,
                            onPressed: () => FilterSortSheet.show(
                              context,
                              initial: dir.filter.value,
                              departments: dir.stats.value.departments,
                              onApply: dir.applyFilter,
                            ),
                            icon: HugeIcon(
                              icon: HugeIcons.strokeRoundedFilterHorizontal,
                              color: theme.colorScheme.onSurface,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DirectorySectionHeader(
                      title: TrKeys.filterEmployeesLabel.tr,
                      hint: TrKeys.filterEmployeesHint.tr,
                    ),
                    Obx(() {
                      final _ = dir.filter.value;
                      return DirectoryQuickTabs(controller: dir);
                    }),
                    const SizedBox(height: 12),
                    Obx(
                      () =>
                          sync.lastSyncError.value.isNotEmpty &&
                              dir.employees.isNotEmpty
                          ? DirectoryBanner(
                              color: AppColors.dangerFor(b),
                              text: sync.lastSyncError.value,
                              actionLabel: TrKeys.retry.tr,
                              onAction: () => sync.syncNow(force: true),
                            )
                          : const SizedBox.shrink(),
                    ),
                    Obx(() {
                      final items = dir.employees.toList();
                      final hasMore = dir.hasMore.value;
                      final tab = dir.activeQuickTab;
                      sync.isSyncing.value;
                      sync.lastSyncError.value;
                      return DirectoryListBody(
                        items: items,
                        hasMore: hasMore,
                        isTrash: tab == 'trash',
                        dir: dir,
                        sync: sync,
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
