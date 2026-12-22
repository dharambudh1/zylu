import 'package:flutter_test/flutter_test.dart';
import 'package:zylu_frontend/core/utils/date_formatter.dart';
import 'package:zylu_frontend/core/utils/validators.dart';

void main() {
  test('validates email, optional phone, and optional http/https URLs', () {
    expect(FormValidators.isValidEmail('asha@zylu.local'), isTrue);
    expect(FormValidators.isValidEmail('bad-email'), isFalse);

    expect(FormValidators.isValidOptionalPhone(null), isTrue);
    expect(FormValidators.isValidOptionalPhone(''), isTrue);
    expect(FormValidators.isValidOptionalPhone('+91 98765-43210'), isTrue);
    expect(FormValidators.isValidOptionalPhone('abc'), isFalse);

    expect(FormValidators.isValidOptionalHttpUrl(null), isTrue);
    expect(FormValidators.isValidOptionalHttpUrl('  '), isTrue);
    expect(
      FormValidators.isValidOptionalHttpUrl('https://cdn.zylu.local/a.png'),
      isTrue,
    );
    expect(
      FormValidators.isValidOptionalHttpUrl('ftp://invalid.local/a.png'),
      isFalse,
    );
  });

  test('formats and parses dates and experience months cleanly', () {
    final parsed = DateFormatter.parseDateOnly('2020-02-29T18:30:00Z');
    expect(parsed, DateTime.utc(2020, 2, 29));
    expect(DateFormatter.toApiDate(parsed), '2020-02-29');
    expect(DateFormatter.toDisplayDate(null), '—');
    expect(DateFormatter.toDisplayDate(parsed), contains('2020'));
    expect(DateFormatter.toDisplayDateTime(null), '—');
    expect(DateFormatter.toDisplayDateTime(parsed), contains('2020'));
    expect(DateFormatter.tryParseDateTime(null), isNull);
    expect(DateFormatter.tryParseDateTime(parsed), parsed);
    expect(DateFormatter.tryParseDateTime('2026-12-22T00:00:00Z')?.year, 2026);
    expect(DateFormatter.tryParseDateTime(123), isNull);
    expect(DateFormatter.formatExperienceMonths(6), '6m');
    expect(DateFormatter.formatExperienceMonths(24), '2y');
    expect(DateFormatter.formatExperienceMonths(27), '2y 3m');
  });
}
