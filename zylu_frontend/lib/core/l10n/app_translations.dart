import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'en_in.dart';
import 'hi_in.dart';
import 'kn_in.dart';
import 'ta_in.dart';
import 'te_in.dart';

/// Supported Indian language descriptor.
class AppLanguageOption {
  const AppLanguageOption({
    required this.code,
    required this.nativeLabel,
    required this.englishLabel,
    required this.locale,
  });

  final String code;
  final String nativeLabel;
  final String englishLabel;
  final Locale locale;
}

class AppTranslations extends Translations {
  static const List<AppLanguageOption> supported = <AppLanguageOption>[
    AppLanguageOption(
      code: 'en_IN',
      nativeLabel: 'English',
      englishLabel: 'English',
      locale: Locale('en', 'IN'),
    ),
    AppLanguageOption(
      code: 'hi_IN',
      nativeLabel: 'हिन्दी',
      englishLabel: 'Hindi',
      locale: Locale('hi', 'IN'),
    ),
    AppLanguageOption(
      code: 'te_IN',
      nativeLabel: 'తెలుగు',
      englishLabel: 'Telugu',
      locale: Locale('te', 'IN'),
    ),
    AppLanguageOption(
      code: 'ta_IN',
      nativeLabel: 'தமிழ்',
      englishLabel: 'Tamil',
      locale: Locale('ta', 'IN'),
    ),
    AppLanguageOption(
      code: 'kn_IN',
      nativeLabel: 'ಕನ್ನಡ',
      englishLabel: 'Kannada',
      locale: Locale('kn', 'IN'),
    ),
  ];

  @override
  Map<String, Map<String, String>> get keys => <String, Map<String, String>>{
    'en_IN': enIn,
    'hi_IN': hiIn,
    'te_IN': teIn,
    'ta_IN': taIn,
    'kn_IN': knIn,
  };

  static Locale localeFromCode(String? code) => supported
      .firstWhere((o) => o.code == code, orElse: () => supported.first)
      .locale;
}
