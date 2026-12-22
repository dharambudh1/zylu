import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../../domain/entities/employee_enums.dart';
import '../controllers/employee_form_controller.dart';
import 'employee_date_field.dart';
import 'enum_labels.dart';

/// Reusable text, date, and dropdown fields for [EmployeeFormScreen].
class EmployeeFormField extends StatelessWidget {
  const EmployeeFormField({
    required this.controller,
    required this.label,
    required this.errorKey,
    required this.formCtrl,
    this.isNumber = false,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String errorKey;
  final EmployeeFormController formCtrl;
  final bool isNumber;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Obx(
      () => TextFormField(
        controller: controller,
        textCapitalization: isNumber
            ? TextCapitalization.none
            : TextCapitalization.words,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          errorText: formCtrl.fieldErrors[errorKey],
        ),
      ),
    ),
  );
}

/// Editable date pickers (joining, resignation, relieving) and employment enums.
class EmployeeFormDropdowns extends StatelessWidget {
  const EmployeeFormDropdowns({required this.formCtrl, super.key});

  final EmployeeFormController formCtrl;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      Obx(
        () => EmployeeDateField(
          label: TrKeys.joiningDate.tr,
          value: formCtrl.joiningDate.value,
          errorText: formCtrl.fieldErrors['joining_date'],
          onPicked: (d) {
            formCtrl.joiningDate.value = d;
            formCtrl.isDirty.value = true;
          },
        ),
      ),
      Obx(
        () => EmployeeDateField(
          label: TrKeys.resignationDate.tr,
          value: formCtrl.resignationDate.value,
          errorText: formCtrl.fieldErrors['resignation_date'],
          onPicked: (d) {
            formCtrl.resignationDate.value = d;
            formCtrl.isDirty.value = true;
          },
          onClear: () {
            formCtrl.resignationDate.value = null;
            formCtrl.isDirty.value = true;
          },
        ),
      ),
      Obx(
        () => EmployeeDateField(
          label: TrKeys.relievingDate.tr,
          value: formCtrl.relievingDate.value,
          errorText: formCtrl.fieldErrors['relieving_date'],
          onPicked: (d) {
            formCtrl.relievingDate.value = d;
            formCtrl.isDirty.value = true;
          },
          onClear: () {
            formCtrl.relievingDate.value = null;
            formCtrl.isDirty.value = true;
          },
        ),
      ),
      Obx(
        () => DropdownButtonFormField<EmploymentStatus>(
          initialValue: formCtrl.status.value,
          decoration: InputDecoration(labelText: TrKeys.employmentStatus.tr),
          items: EmploymentStatus.values
              .map(
                (s) => DropdownMenuItem<EmploymentStatus>(
                  value: s,
                  child: Text(EnumLabels.status(s)),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) {
              formCtrl.status.value = v;
              formCtrl.isDirty.value = true;
            }
          },
        ),
      ),
      const SizedBox(height: 12),
      Obx(
        () => DropdownButtonFormField<EmploymentType>(
          initialValue: formCtrl.type.value,
          decoration: InputDecoration(labelText: TrKeys.employmentType.tr),
          items: EmploymentType.values
              .map(
                (t) => DropdownMenuItem<EmploymentType>(
                  value: t,
                  child: Text(EnumLabels.type(t)),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) {
              formCtrl.type.value = v;
              formCtrl.isDirty.value = true;
            }
          },
        ),
      ),
      const SizedBox(height: 12),
      Obx(
        () => DropdownButtonFormField<WorkMode>(
          initialValue: formCtrl.workMode.value,
          decoration: InputDecoration(labelText: TrKeys.workMode.tr),
          items: WorkMode.values
              .map(
                (m) => DropdownMenuItem<WorkMode>(
                  value: m,
                  child: Text(EnumLabels.workMode(m)),
                ),
              )
              .toList(),
          onChanged: (v) {
            formCtrl.workMode.value = v;
            formCtrl.isDirty.value = true;
          },
        ),
      ),
      const SizedBox(height: 12),
    ],
  );
}
