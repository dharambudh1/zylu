import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';

/// Reusable confirmation dialog for destructive or discard actions.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    required this.message,
    required this.confirmLabel,
    this.isDestructive = false,
    super.key,
  });

  final String message;
  final String confirmLabel;
  final bool isDestructive;

  static Future<bool> show(
    BuildContext context, {
    required String message,
    required String confirmLabel,
    bool isDestructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        message: message,
        confirmLabel: confirmLabel,
        isDestructive: isDestructive,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.primary;
    return AlertDialog(
      content: Text(message),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(TrKeys.cancel.tr),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(backgroundColor: color),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}
