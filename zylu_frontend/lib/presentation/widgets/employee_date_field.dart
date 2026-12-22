import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/utils/date_formatter.dart';

/// Bordered, tap-to-pick date field styled consistently with `TextFormField`.
/// Supports optional clearing for nullable dates (resignation / relieving).
class EmployeeDateField extends StatelessWidget {
  const EmployeeDateField({
    required this.label,
    required this.value,
    required this.onPicked,
    this.errorText,
    this.onClear,
    super.key,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onPicked;
  final String? errorText;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final display = value == null ? '—' : DateFormatter.toDisplayDate(value!);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final initial = (value ?? DateTime.now()).toLocal();
          final picked = await showDatePicker(
            context: context,
            initialDate: initial,
            firstDate: DateTime(1970),
            lastDate: DateTime(2040),
          );
          if (picked != null) onPicked(picked);
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            errorText: errorText,
            suffixIcon: value != null && onClear != null
                ? IconButton(
                    onPressed: onClear,
                    icon: HugeIcon(
                      icon: HugeIcons.strokeRoundedCancel01,
                      color: scheme.onSurfaceVariant,
                      size: 16,
                    ),
                  )
                : Center(
                    widthFactor: 1,
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedCalendar03,
                      color: scheme.onSurfaceVariant,
                      size: 18,
                    ),
                  ),
          ),
          child: Text(
            display,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: value == null ? scheme.onSurfaceVariant : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
