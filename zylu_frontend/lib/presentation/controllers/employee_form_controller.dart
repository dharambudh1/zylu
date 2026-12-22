import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/employee.dart';
import '../../domain/entities/employee_enums.dart';
import '../../domain/services/employee_tenure_calculator.dart';
import '../../domain/usecases/employee_usecases.dart';
import 'employee_form_validator.dart';

/// Manages Add / Edit employee form state, cross-field validation & saving.
class EmployeeFormController extends GetxController {
  EmployeeFormController({required this._saveEmployee, this.existing});

  final SaveEmployeeUseCase _saveEmployee;
  final Employee? existing;
  final Uuid _uuid = const Uuid();
  final EmployeeTenureCalculator _calc = const EmployeeTenureCalculator();

  late final TextEditingController codeCtrl;
  late final TextEditingController firstNameCtrl;
  late final TextEditingController lastNameCtrl;
  late final TextEditingController emailCtrl;
  late final TextEditingController phoneCtrl;
  late final TextEditingController designationCtrl;
  late final TextEditingController departmentCtrl;
  late final TextEditingController totalExpCtrl;
  late final TextEditingController relevantExpCtrl;
  late final TextEditingController locationCtrl;
  late final TextEditingController photoUrlCtrl;
  late final TextEditingController notesCtrl;

  final Rx<DateTime> joiningDate = DateTime.now().toUtc().obs;
  final Rxn<DateTime> resignationDate = Rxn<DateTime>();
  final Rxn<DateTime> relievingDate = Rxn<DateTime>();
  final Rx<EmploymentStatus> status = EmploymentStatus.active.obs;
  final Rx<EmploymentType> type = EmploymentType.fullTime.obs;
  final Rxn<WorkMode> workMode = Rxn<WorkMode>(WorkMode.hybrid);
  final RxBool isSaving = false.obs;
  final RxMap<String, String> fieldErrors = <String, String>{}.obs;
  final RxBool isDirty = false.obs;

  bool get isEditing => existing != null;

  @override
  void onInit() {
    super.onInit();
    final e = existing;
    codeCtrl = TextEditingController(text: e?.employeeCode ?? '');
    firstNameCtrl = TextEditingController(text: e?.firstName ?? '');
    lastNameCtrl = TextEditingController(text: e?.lastName ?? '');
    emailCtrl = TextEditingController(text: e?.email ?? '');
    phoneCtrl = TextEditingController(text: e?.phoneNumber ?? '');
    designationCtrl = TextEditingController(text: e?.designation ?? '');
    departmentCtrl = TextEditingController(text: e?.department ?? '');
    totalExpCtrl = TextEditingController(
      text: e?.totalExperienceMonths.toString() ?? '0',
    );
    relevantExpCtrl = TextEditingController(
      text: e?.relevantExperienceMonths.toString() ?? '0',
    );
    locationCtrl = TextEditingController(text: e?.workLocation ?? '');
    photoUrlCtrl = TextEditingController(text: e?.photoUrl ?? '');
    notesCtrl = TextEditingController(text: e?.notes ?? '');
    if (e != null) {
      joiningDate.value = e.joiningDate;
      resignationDate.value = e.resignationDate;
      relievingDate.value = e.relievingDate;
      status.value = e.employmentStatus;
      type.value = e.employmentType;
      workMode.value = e.workMode;
      fieldErrors.assignAll(e.validationErrors);
    }
    for (final c in _allControllers) {
      c.addListener(() => isDirty.value = true);
    }
  }

  List<TextEditingController> get _allControllers => <TextEditingController>[
    codeCtrl,
    firstNameCtrl,
    lastNameCtrl,
    emailCtrl,
    phoneCtrl,
    designationCtrl,
    departmentCtrl,
    totalExpCtrl,
    relevantExpCtrl,
    locationCtrl,
    photoUrlCtrl,
    notesCtrl,
  ];

  bool validate() {
    final errors = EmployeeFormValidator.validateAll(
      code: codeCtrl.text,
      firstName: firstNameCtrl.text,
      lastName: lastNameCtrl.text,
      email: emailCtrl.text,
      phone: phoneCtrl.text,
      designation: designationCtrl.text,
      department: departmentCtrl.text,
      location: locationCtrl.text,
      photoUrl: photoUrlCtrl.text,
      notes: notesCtrl.text,
      totalExp: totalExpCtrl.text,
      relevantExp: relevantExpCtrl.text,
      joiningDate: joiningDate.value,
      resignationDate: resignationDate.value,
      relievingDate: relievingDate.value,
    );
    fieldErrors.assignAll(errors);
    return errors.isEmpty;
  }

  Future<Employee?> submit() async {
    if (!validate()) return null;
    isSaving.value = true;
    try {
      final now = DateTime.now().toUtc();
      final totalExp = int.parse(totalExpCtrl.text.trim());
      final relExp = int.parse(relevantExpCtrl.text.trim());
      final tenure = _calc.calculate(
        joiningDate: joiningDate.value,
        status: status.value,
        relievingDate: relievingDate.value,
      );
      final employee = Employee(
        id: existing?.id ?? _uuid.v4(),
        employeeCode: codeCtrl.text.trim().toUpperCase(),
        photoUrl: _nullable(photoUrlCtrl.text),
        firstName: firstNameCtrl.text.trim(),
        lastName: lastNameCtrl.text.trim(),
        email: emailCtrl.text.trim().toLowerCase(),
        phoneNumber: _nullable(phoneCtrl.text),
        designation: designationCtrl.text.trim(),
        department: departmentCtrl.text.trim(),
        totalExperienceMonths: totalExp,
        relevantExperienceMonths: relExp,
        joiningDate: EmployeeTenureCalculator.dateOnly(joiningDate.value),
        resignationDate: resignationDate.value == null
            ? null
            : EmployeeTenureCalculator.dateOnly(resignationDate.value!),
        relievingDate: relievingDate.value == null
            ? null
            : EmployeeTenureCalculator.dateOnly(relievingDate.value!),
        employmentStatus: status.value,
        employmentType: type.value,
        workLocation: _nullable(locationCtrl.text),
        workMode: workMode.value,
        notes: _nullable(notesCtrl.text),
        clientUpdatedAt: now,
        version: existing?.version ?? 1,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
        deletedAt: existing?.deletedAt,
        tenure: tenure,
        pendingOperation: existing?.pendingOperation ?? PendingOperation.none,
      );
      final saved = await _saveEmployee(employee, isNew: !isEditing);
      isDirty.value = false;
      return saved;
    } finally {
      isSaving.value = false;
    }
  }

  static String? _nullable(String raw) =>
      raw.trim().isEmpty ? null : raw.trim();

  @override
  void onClose() {
    for (final c in _allControllers) {
      c.dispose();
    }
    super.onClose();
  }
}
