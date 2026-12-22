import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/utils/validators.dart';

/// Strict field-by-field validator helper for `EmployeeFormController`.
class EmployeeFormValidator {
  EmployeeFormValidator._();

  static Map<String, String> validateAll({
    required String code,
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String designation,
    required String department,
    required String location,
    required String photoUrl,
    required String notes,
    required String totalExp,
    required String relevantExp,
    required DateTime joiningDate,
    DateTime? resignationDate,
    DateTime? relievingDate,
  }) {
    final errors = <String, String>{};
    if (!FormValidators.isValidEmployeeCode(code)) {
      errors['employee_code'] = TrKeys.requiredField.tr;
    }
    if (!FormValidators.isValidName(firstName)) {
      errors['first_name'] = TrKeys.requiredField.tr;
    }
    if (!FormValidators.isValidName(lastName)) {
      errors['last_name'] = TrKeys.requiredField.tr;
    }
    if (!FormValidators.isValidEmail(email)) {
      errors['email'] = TrKeys.invalidEmail.tr;
    }
    if (!FormValidators.isValidOptionalPhone(phone)) {
      errors['phone_number'] = TrKeys.invalidRange.tr;
    }
    if (!FormValidators.isValidDesignation(designation)) {
      errors['designation'] = TrKeys.requiredField.tr;
    }
    if (!FormValidators.isValidDepartment(department)) {
      errors['department'] = TrKeys.requiredField.tr;
    }
    if (!FormValidators.isValidOptionalLocation(location)) {
      errors['work_location'] = TrKeys.requiredField.tr;
    }
    if (!FormValidators.isValidOptionalHttpUrl(photoUrl)) {
      errors['photo_url'] = TrKeys.invalidEmail.tr;
    }
    if (!FormValidators.isValidOptionalNotes(notes)) {
      errors['notes'] = TrKeys.invalidRange.tr;
    }
    final total = int.tryParse(totalExp.trim());
    final rel = int.tryParse(relevantExp.trim());
    if (!FormValidators.isValidExperienceMonths(total)) {
      errors['total_experience_months'] = TrKeys.requiredField.tr;
    }
    if (!FormValidators.isValidExperienceMonths(rel) ||
        (total != null && rel != null && rel > total)) {
      errors['relevant_experience_months'] = TrKeys.invalidRange.tr;
    }
    if (resignationDate != null && resignationDate.isBefore(joiningDate)) {
      errors['resignation_date'] = TrKeys.invalidDateOrder.tr;
    }
    final minRel = resignationDate ?? joiningDate;
    if (relievingDate != null && relievingDate.isBefore(minRel)) {
      errors['relieving_date'] = TrKeys.invalidDateOrder.tr;
    }
    return errors;
  }
}
