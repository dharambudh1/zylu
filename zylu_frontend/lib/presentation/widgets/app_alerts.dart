import 'package:alert_info/alert_info.dart';
import 'package:flutter/material.dart';

/// Thin wrapper around `alert_info` for crisp animated notifications.
class AppAlerts {
  AppAlerts._();

  static void show(
    BuildContext context, {
    required String message,
    TypeInfo type = TypeInfo.info,
  }) {
    AlertInfo.show(context: context, text: message, typeInfo: type);
  }
}
