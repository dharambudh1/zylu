/// Strict `.trim()`-aware validators matching backend `FormRequest` rules
/// for every single Employee and Auth field.
class FormValidators {
  FormValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _phoneRegex = RegExp(r'^\+?[0-9\s\-()]{7,20}$');
  static final RegExp _codeRegex = RegExp(r'^[A-Z0-9][A-Z0-9\-_]{2,31}$');

  static bool isValidEmployeeCode(String value) =>
      _codeRegex.hasMatch(value.trim().toUpperCase());

  static bool isValidName(String value) {
    final len = value.trim().length;
    return len >= 1 && len <= 80;
  }

  static bool isValidEmail(String value) {
    final trimmed = value.trim();
    return trimmed.length <= 255 && _emailRegex.hasMatch(trimmed);
  }

  static bool isValidOptionalPhone(String? value) {
    if (value == null || value.trim().isEmpty) return true;
    final trimmed = value.trim();
    return trimmed.length <= 24 && _phoneRegex.hasMatch(trimmed);
  }

  static bool isValidDesignation(String value) {
    final len = value.trim().length;
    return len >= 2 && len <= 120;
  }

  static bool isValidDepartment(String value) {
    final len = value.trim().length;
    return len >= 2 && len <= 100;
  }

  static bool isValidOptionalLocation(String? value) {
    if (value == null || value.trim().isEmpty) return true;
    final len = value.trim().length;
    return len >= 2 && len <= 120;
  }

  static bool isValidOptionalNotes(String? value) {
    if (value == null || value.trim().isEmpty) return true;
    return value.trim().length <= 1000;
  }

  static bool isValidOptionalHttpUrl(String? value) {
    if (value == null || value.trim().isEmpty) return true;
    final trimmed = value.trim();
    if (trimmed.length > 2048) return false;
    final uri = Uri.tryParse(trimmed);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  static bool isValidExperienceMonths(int? value) =>
      value != null && value >= 0 && value <= 1200;
}
