import 'package:alert_info/alert_info.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/employee.dart';
import '../../domain/usecases/employee_usecases.dart';
import '../controllers/directory_controller.dart';
import '../controllers/employee_form_controller.dart';
import '../widgets/app_alerts.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/employee_form_body.dart';
import '../widgets/platform_back_button.dart';

/// Add / Edit employee form with floating Save CTA, Delete action & unsaved guard.
class EmployeeFormScreen extends StatefulWidget {
  const EmployeeFormScreen({
    required this.saveEmployee,
    this.existing,
    super.key,
  });

  final SaveEmployeeUseCase saveEmployee;
  final Employee? existing;

  @override
  State<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  late final EmployeeFormController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = EmployeeFormController(
      saveEmployee: widget.saveEmployee,
      existing: widget.existing,
    )..onInit();
  }

  @override
  void dispose() {
    _ctrl.onClose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final title = _ctrl.isEditing
        ? TrKeys.editEmployee.tr
        : TrKeys.addEmployee.tr;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (!_ctrl.isDirty.value) {
          Get.back<void>();
          return;
        }
        final discard = await ConfirmDialog.show(
          context,
          message: TrKeys.unsavedChanges.tr,
          confirmLabel: TrKeys.discard.tr,
          isDestructive: true,
        );
        if (discard) Get.back<void>();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: const PlatformBackButton(),
          title: Text(title),
          actions: <Widget>[
            if (_ctrl.isEditing && !widget.existing!.isDeleted)
              IconButton(
                tooltip: TrKeys.delete.tr,
                onPressed: () async {
                  final ok = await ConfirmDialog.show(
                    context,
                    message: TrKeys.confirmDelete.tr,
                    confirmLabel: TrKeys.delete.tr,
                    isDestructive: true,
                  );
                  if (!ok) return;
                  await Get.find<DirectoryController>().moveToTrash(
                    widget.existing!.id,
                  );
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
        floatingActionButton: Obx(
          () => FloatingActionButton.extended(
            onPressed: _ctrl.isSaving.value
                ? null
                : () async {
                    final saved = await _ctrl.submit();
                    if (saved != null && context.mounted) {
                      AppAlerts.show(
                        context,
                        message: TrKeys.savedOffline.tr,
                        type: TypeInfo.success,
                      );
                      Get.back<void>();
                    }
                  },
            icon: _ctrl.isSaving.value
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme.colorScheme.onPrimary,
                    ),
                  )
                : HugeIcon(
                    icon: HugeIcons.strokeRoundedFloppyDisk,
                    color: theme.colorScheme.onPrimary,
                    size: 18,
                  ),
            label: Text(TrKeys.save.tr),
          ),
        ),
        body: SafeArea(top: false, child: EmployeeFormBody(formCtrl: _ctrl)),
      ),
    );
  }
}
