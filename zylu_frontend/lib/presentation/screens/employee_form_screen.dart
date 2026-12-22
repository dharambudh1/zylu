import 'package:alert_info/alert_info.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../../domain/entities/employee.dart';
import '../../domain/usecases/employee_usecases.dart';
import '../controllers/employee_form_controller.dart';
import '../widgets/app_alerts.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/employee_form_fields.dart';
import '../widgets/platform_back_button.dart';

/// Add / Edit employee form with cross-field validation & unsaved guard.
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
        appBar: AppBar(leading: const PlatformBackButton(), title: Text(title)),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
            children: <Widget>[
              EmployeeFormField(
                controller: _ctrl.codeCtrl,
                label: TrKeys.employeeCode.tr,
                errorKey: 'employee_code',
                formCtrl: _ctrl,
              ),
              EmployeeFormField(
                controller: _ctrl.firstNameCtrl,
                label: TrKeys.firstName.tr,
                errorKey: 'first_name',
                formCtrl: _ctrl,
              ),
              EmployeeFormField(
                controller: _ctrl.lastNameCtrl,
                label: TrKeys.lastName.tr,
                errorKey: 'last_name',
                formCtrl: _ctrl,
              ),
              EmployeeFormField(
                controller: _ctrl.emailCtrl,
                label: TrKeys.email.tr,
                errorKey: 'email',
                formCtrl: _ctrl,
              ),
              EmployeeFormField(
                controller: _ctrl.phoneCtrl,
                label: TrKeys.phone.tr,
                errorKey: 'phone_number',
                formCtrl: _ctrl,
              ),
              EmployeeFormField(
                controller: _ctrl.designationCtrl,
                label: TrKeys.designation.tr,
                errorKey: 'designation',
                formCtrl: _ctrl,
              ),
              EmployeeFormField(
                controller: _ctrl.departmentCtrl,
                label: TrKeys.department.tr,
                errorKey: 'department',
                formCtrl: _ctrl,
              ),
              EmployeeFormField(
                controller: _ctrl.totalExpCtrl,
                label: TrKeys.totalExp.tr,
                errorKey: 'total_experience_months',
                formCtrl: _ctrl,
                isNumber: true,
              ),
              EmployeeFormField(
                controller: _ctrl.relevantExpCtrl,
                label: TrKeys.relevantExp.tr,
                errorKey: 'relevant_experience_months',
                formCtrl: _ctrl,
                isNumber: true,
              ),
              EmployeeFormDropdowns(formCtrl: _ctrl),
              EmployeeFormField(
                controller: _ctrl.locationCtrl,
                label: TrKeys.workLocation.tr,
                errorKey: 'work_location',
                formCtrl: _ctrl,
              ),
              EmployeeFormField(
                controller: _ctrl.photoUrlCtrl,
                label: TrKeys.photoUrl.tr,
                errorKey: 'photo_url',
                formCtrl: _ctrl,
              ),
              EmployeeFormField(
                controller: _ctrl.notesCtrl,
                label: TrKeys.notes.tr,
                errorKey: 'notes',
                formCtrl: _ctrl,
              ),
              const SizedBox(height: 16),
              Obx(
                () => ElevatedButton(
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
                  child: Text(TrKeys.save.tr),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
