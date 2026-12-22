import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../../domain/entities/employee_enums.dart';
import '../../domain/entities/employee_filter.dart';
import '../widgets/enum_labels.dart';

/// Combined modal bottom sheet for multi-facet filters and sorting.
class FilterSortSheet extends StatefulWidget {
  const FilterSortSheet({
    required this.initial,
    required this.departments,
    required this.onApply,
    super.key,
  });

  final EmployeeFilter initial;
  final List<String> departments;
  final ValueChanged<EmployeeFilter> onApply;

  static Future<void> show(
    BuildContext context, {
    required EmployeeFilter initial,
    required List<String> departments,
    required ValueChanged<EmployeeFilter> onApply,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => FilterSortSheet(
      initial: initial,
      departments: departments,
      onApply: onApply,
    ),
  );

  @override
  State<FilterSortSheet> createState() => _FilterSortSheetState();
}

class _FilterSortSheetState extends State<FilterSortSheet> {
  late EmployeeFilter _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  '${TrKeys.filters.tr} & ${TrKeys.sort.tr}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      setState(() => _draft = const EmployeeFilter()),
                  child: Text(TrKeys.reset.tr),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(TrKeys.employmentStatus.tr, style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: EmploymentStatus.values.map((s) {
                final selected = _draft.status == s;
                return ChoiceChip(
                  label: Text(EnumLabels.status(s)),
                  selected: selected,
                  onSelected: (_) => setState(
                    () => _draft = _draft.copyWith(
                      status: selected ? null : s,
                      clearStatus: selected,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Text(TrKeys.workMode.tr, style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: WorkMode.values.map((m) {
                final selected = _draft.workMode == m;
                return ChoiceChip(
                  label: Text(EnumLabels.workMode(m)),
                  selected: selected,
                  onSelected: (_) => setState(
                    () => _draft = _draft.copyWith(
                      workMode: selected ? null : m,
                      clearWorkMode: selected,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Text(TrKeys.sort.tr, style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children:
                  <EmployeeSortField>[
                    EmployeeSortField.updatedAt,
                    EmployeeSortField.joiningDate,
                    EmployeeSortField.firstName,
                    EmployeeSortField.employeeCode,
                    EmployeeSortField.totalExperienceMonths,
                  ].map((field) {
                    final selected = _draft.sortBy == field;
                    return ChoiceChip(
                      label: Text(field.apiValue.replaceAll('_', ' ')),
                      selected: selected,
                      onSelected: (_) => setState(
                        () => _draft = _draft.copyWith(
                          sortBy: field,
                          ascending: selected ? !_draft.ascending : true,
                        ),
                      ),
                    );
                  }).toList(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  widget.onApply(_draft);
                  Navigator.of(context).pop();
                },
                child: Text(TrKeys.apply.tr),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
