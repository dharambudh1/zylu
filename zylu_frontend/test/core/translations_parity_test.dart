import 'package:flutter_test/flutter_test.dart';
import 'package:zylu_frontend/core/l10n/app_translations.dart';
import 'package:zylu_frontend/core/l10n/tr_keys.dart';

void main() {
  test('all 5 Indian languages define every TrKeys entry non-empty', () {
    final translations = AppTranslations();
    final maps = translations.keys;

    expect(
      maps.keys,
      containsAll(<String>['en_IN', 'hi_IN', 'te_IN', 'ta_IN', 'kn_IN']),
    );
    expect(AppTranslations.supported.length, 5);
    expect(AppTranslations.localeFromCode('hi_IN').languageCode, 'hi');
    expect(AppTranslations.localeFromCode('unknown').languageCode, 'en');

    for (final entry in maps.entries) {
      for (final key in TrKeys.allKeys) {
        final value = entry.value[key];
        expect(
          value,
          isNotNull,
          reason: 'Missing key "$key" in locale ${entry.key}',
        );
        expect(
          value!.trim(),
          isNotEmpty,
          reason: 'Empty value for key "$key" in locale ${entry.key}',
        );
      }
    }
  });
}
