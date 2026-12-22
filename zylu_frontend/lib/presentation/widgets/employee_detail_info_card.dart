import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/entities/employee.dart';
import 'enum_labels.dart';

/// Key/value metadata card for [EmployeeDetailScreen].
class EmployeeDetailInfoCard extends StatelessWidget {
  const EmployeeDetailInfoCard({required this.employee, super.key});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final t = employee.tenure;
    final tenureText =
        '${t.years}${TrKeys.yearsShort.tr} ${t.months}${TrKeys.monthsShort.tr} '
        '${t.days}${TrKeys.daysShort.tr} (${t.experienceMonths}m)';
    final mode = employee.workMode == null
        ? '—'
        : EnumLabels.workMode(employee.workMode!);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            _RowItem(label: TrKeys.tenure.tr, value: tenureText),
            _RowItem(label: TrKeys.email.tr, value: employee.email),
            _RowItem(
              label: TrKeys.phone.tr,
              value: employee.phoneNumber ?? '—',
            ),
            _RowItem(
              label: TrKeys.employmentStatus.tr,
              value: EnumLabels.status(employee.employmentStatus),
            ),
            _RowItem(
              label: TrKeys.employmentType.tr,
              value: EnumLabels.type(employee.employmentType),
            ),
            _RowItem(label: TrKeys.workMode.tr, value: mode),
            _RowItem(
              label: TrKeys.workLocation.tr,
              value: employee.workLocation ?? '—',
            ),
            _RowItem(
              label: TrKeys.totalExp.tr,
              value: DateFormatter.formatExperienceMonths(
                employee.totalExperienceMonths,
              ),
            ),
            _RowItem(
              label: TrKeys.relevantExp.tr,
              value: DateFormatter.formatExperienceMonths(
                employee.relevantExperienceMonths,
              ),
            ),
            _RowItem(
              label: TrKeys.joiningDate.tr,
              value: DateFormatter.toDisplayDate(employee.joiningDate),
            ),
            _RowItem(
              label: TrKeys.resignationDate.tr,
              value: DateFormatter.toDisplayDate(employee.resignationDate),
            ),
            _RowItem(
              label: TrKeys.relievingDate.tr,
              value: DateFormatter.toDisplayDate(employee.relievingDate),
            ),
            if (employee.notes != null && employee.notes!.isNotEmpty)
              _RowItem(label: TrKeys.notes.tr, value: employee.notes!),
          ],
        ),
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  const _RowItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 148,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
