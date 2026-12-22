import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/l10n/app_translations.dart';
import '../../data/datasources/local_session_store.dart';

/// Persists and switches across the 5 supported Indian languages.
class LocaleController extends GetxController {
  LocaleController(this._store, {Future<void> Function(Locale)? applyLocale})
    : _applyLocale = applyLocale ?? Get.updateLocale;

  final LocalSessionStore _store;
  final Future<void> Function(Locale) _applyLocale;
  final RxString localeCode = 'en_IN'.obs;

  Locale get currentLocale => AppTranslations.localeFromCode(localeCode.value);

  @override
  void onInit() {
    super.onInit();
    final saved = _store.readLocaleCode();
    if (saved != null &&
        AppTranslations.supported.any((o) => o.code == saved)) {
      localeCode.value = saved;
    }
  }

  Future<void> setLocale(String code) async {
    localeCode.value = code;
    final locale = AppTranslations.localeFromCode(code);
    await _applyLocale(locale);
    await _store.saveLocaleCode(code);
  }
}
