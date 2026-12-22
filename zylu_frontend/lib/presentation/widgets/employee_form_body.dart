import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../controllers/employee_form_controller.dart';
import 'employee_form_fields.dart';

/// Scrollable list of every editable employee field for [EmployeeFormScreen].
class EmployeeFormBody extends StatelessWidget {
  const EmployeeFormBody({required this.formCtrl, super.key});

  final EmployeeFormController formCtrl;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
    children: <Widget>[
      EmployeeFormField(
        controller: formCtrl.codeCtrl,
        label: TrKeys.employeeCode.tr,
        errorKey: 'employee_code',
        formCtrl: formCtrl,
      ),
      EmployeeFormField(
        controller: formCtrl.firstNameCtrl,
        label: TrKeys.firstName.tr,
        errorKey: 'first_name',
        formCtrl: formCtrl,
      ),
      EmployeeFormField(
        controller: formCtrl.lastNameCtrl,
        label: TrKeys.lastName.tr,
        errorKey: 'last_name',
        formCtrl: formCtrl,
      ),
      EmployeeFormField(
        controller: formCtrl.emailCtrl,
        label: TrKeys.email.tr,
        errorKey: 'email',
        formCtrl: formCtrl,
      ),
      EmployeeFormField(
        controller: formCtrl.phoneCtrl,
        label: TrKeys.phone.tr,
        errorKey: 'phone_number',
        formCtrl: formCtrl,
      ),
      EmployeeFormField(
        controller: formCtrl.designationCtrl,
        label: TrKeys.designation.tr,
        errorKey: 'designation',
        formCtrl: formCtrl,
      ),
      EmployeeFormField(
        controller: formCtrl.departmentCtrl,
        label: TrKeys.department.tr,
        errorKey: 'department',
        formCtrl: formCtrl,
      ),
      EmployeeFormField(
        controller: formCtrl.totalExpCtrl,
        label: TrKeys.totalExp.tr,
        errorKey: 'total_experience_months',
        formCtrl: formCtrl,
        isNumber: true,
      ),
      EmployeeFormField(
        controller: formCtrl.relevantExpCtrl,
        label: TrKeys.relevantExp.tr,
        errorKey: 'relevant_experience_months',
        formCtrl: formCtrl,
        isNumber: true,
      ),
      EmployeeFormDropdowns(formCtrl: formCtrl),
      EmployeeFormField(
        controller: formCtrl.locationCtrl,
        label: TrKeys.workLocation.tr,
        errorKey: 'work_location',
        formCtrl: formCtrl,
      ),
      EmployeeFormField(
        controller: formCtrl.photoUrlCtrl,
        label: TrKeys.photoUrl.tr,
        errorKey: 'photo_url',
        formCtrl: formCtrl,
      ),
      EmployeeFormField(
        controller: formCtrl.notesCtrl,
        label: TrKeys.notes.tr,
        errorKey: 'notes',
        formCtrl: formCtrl,
      ),
    ],
  );
}
