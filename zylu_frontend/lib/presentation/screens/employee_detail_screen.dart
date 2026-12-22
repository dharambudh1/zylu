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

/// Full employee detail view with tenure trophy card and floating Edit/Restore CTA.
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
          IconButton(
            tooltip: employee.isDeleted
                ? TrKeys.forceDelete.tr
                : TrKeys.delete.tr,
            onPressed: () async {
              final ok = await ConfirmDialog.show(
                context,
                message: employee.isDeleted
                    ? TrKeys.confirmForceDelete.tr
                    : TrKeys.confirmDelete.tr,
                confirmLabel: employee.isDeleted
                    ? TrKeys.forceDelete.tr
                    : TrKeys.delete.tr,
                isDestructive: true,
              );
              if (!ok) return;
              if (employee.isDeleted) {
                await dir.deletePermanently(employee.id);
              } else {
                await dir.moveToTrash(employee.id);
              }
              Get.back<void>();
            },
            icon: HugeIcon(
              icon: HugeIcons.strokeRoundedDelete02,
              color: AppColors.dangerFor(b),
              size: 20,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (employee.isDeleted) {
            await dir.restoreFromTrash(employee.id);
            Get.back<void>();
            return;
          }
          await Get.offNamed<void>(AppRoutes.form, arguments: employee);
        },
        icon: HugeIcon(
          icon: employee.isDeleted
              ? HugeIcons.strokeRoundedRestoreBin
              : HugeIcons.strokeRoundedEdit02,
          color: theme.colorScheme.onPrimary,
          size: 18,
        ),
        label: Text(
          employee.isDeleted ? TrKeys.restore.tr : TrKeys.editEmployee.tr,
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: <Widget>[
            EmployeeDetailHeader(employee: employee),
            const SizedBox(height: 14),
            EmployeeDetailInfoCard(employee: employee),
          ],
        ),
      ),
    );
  }
}
