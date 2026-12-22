import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/employee.dart';
import '../controllers/directory_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/employee_detail_parts.dart';
import '../widgets/platform_back_button.dart';

/// Full employee detail view with tenure trophy card and lifecycle actions.
class EmployeeDetailScreen extends StatelessWidget {
  const EmployeeDetailScreen({required this.employee, super.key});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final dir = Get.find<DirectoryController>();
    final theme = Theme.of(context);
    final b = theme.brightness;

    return Scaffold(
      appBar: AppBar(
        leading: const PlatformBackButton(),
        title: Text(employee.employeeCode),
        actions: <Widget>[
          if (!employee.isDeleted)
            IconButton(
              tooltip: TrKeys.editEmployee.tr,
              onPressed: () =>
                  Get.offNamed<void>(AppRoutes.form, arguments: employee),
              icon: HugeIcon(
                icon: HugeIcons.strokeRoundedEdit02,
                color: theme.colorScheme.onSurface,
                size: 20,
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            EmployeeDetailHeader(employee: employee),
            const SizedBox(height: 14),
            EmployeeDetailInfoCard(employee: employee),
            const SizedBox(height: 18),
            if (!employee.isDeleted)
              OutlinedButton.icon(
                onPressed: () async {
                  final ok = await ConfirmDialog.show(
                    context,
                    message: TrKeys.confirmDelete.tr,
                    confirmLabel: TrKeys.delete.tr,
                    isDestructive: true,
                  );
                  if (!ok) return;
                  await dir.moveToTrash(employee.id);
                  Get.back<void>();
                },
                icon: HugeIcon(
                  icon: HugeIcons.strokeRoundedDelete02,
                  color: AppColors.dangerFor(b),
                  size: 18,
                ),
                label: Text(
                  TrKeys.delete.tr,
                  style: TextStyle(color: AppColors.dangerFor(b)),
                ),
              )
            else
              Row(
                children: <Widget>[
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await dir.restoreFromTrash(employee.id);
                        Get.back<void>();
                      },
                      child: Text(TrKeys.restore.tr),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final ok = await ConfirmDialog.show(
                          context,
                          message: TrKeys.confirmForceDelete.tr,
                          confirmLabel: TrKeys.forceDelete.tr,
                          isDestructive: true,
                        );
                        if (!ok) return;
                        await dir.deletePermanently(employee.id);
                        Get.back<void>();
                      },
                      child: Text(
                        TrKeys.forceDelete.tr,
                        style: TextStyle(color: AppColors.dangerFor(b)),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
