import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/entities/employee_enums.dart';
import '../controllers/employee_form_controller.dart';
import 'enum_labels.dart';

/// Reusable text and dropdown fields for [EmployeeFormScreen].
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
      () => TextField(
        controller: controller,
        textAlignVertical: TextAlignVertical.center,
        style: AppTextStyles.inputText,
        strutStyle: AppTextStyles.inputStrut,
        cursorHeight: AppTextStyles.inputCursorHeight,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          errorText: formCtrl.fieldErrors[errorKey],
        ),
      ),
    ),
  );
}

class EmployeeFormDropdowns extends StatelessWidget {
  const EmployeeFormDropdowns({required this.formCtrl, super.key});

  final EmployeeFormController formCtrl;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      Obx(
        () => ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(TrKeys.joiningDate.tr),
          subtitle: Text(
            DateFormatter.toDisplayDate(formCtrl.joiningDate.value),
          ),
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: formCtrl.joiningDate.value.toLocal(),
              firstDate: DateTime(1970),
              lastDate: DateTime(2040),
            );
            if (picked != null) formCtrl.joiningDate.value = picked;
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
            if (v != null) formCtrl.status.value = v;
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
            if (v != null) formCtrl.type.value = v;
          },
        ),
      ),
      const SizedBox(height: 12),
    ],
  );
}
