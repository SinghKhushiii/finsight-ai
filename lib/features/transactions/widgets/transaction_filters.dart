import 'package:flutter/material.dart';

import '../../../models/expense_transaction.dart';

class TransactionFilterState {
  const TransactionFilterState({
    this.query = '',
    this.department,
    this.category,
    this.vendor,
    this.status,
    this.risk,
    this.duplicateOnly = false,
    this.personalOnly = false,
    this.flaggedOnly = false,
  });

  final String query;
  final String? department;
  final String? category;
  final String? vendor;
  final String? status;
  final String? risk;
  final bool duplicateOnly;
  final bool personalOnly;
  final bool flaggedOnly;

  TransactionFilterState copyWith({
    String? query,
    String? department,
    String? category,
    String? vendor,
    String? status,
    String? risk,
    bool? duplicateOnly,
    bool? personalOnly,
    bool? flaggedOnly,
    bool clearDepartment = false,
    bool clearCategory = false,
    bool clearVendor = false,
    bool clearStatus = false,
    bool clearRisk = false,
  }) =>
      TransactionFilterState(
        query: query ?? this.query,
        department: clearDepartment ? null : department ?? this.department,
        category: clearCategory ? null : category ?? this.category,
        vendor: clearVendor ? null : vendor ?? this.vendor,
        status: clearStatus ? null : status ?? this.status,
        risk: clearRisk ? null : risk ?? this.risk,
        duplicateOnly: duplicateOnly ?? this.duplicateOnly,
        personalOnly: personalOnly ?? this.personalOnly,
        flaggedOnly: flaggedOnly ?? this.flaggedOnly,
      );

  bool matches(ExpenseTransaction row) {
    final search = query.toLowerCase();
    final haystack =
        '${row.txnRef} ${row.vendorName} ${row.submitter} ${row.description}'
            .toLowerCase();
    if (search.isNotEmpty && !haystack.contains(search)) {
      return false;
    }
    if (department != null && row.department != department) return false;
    if (category != null && row.category != category) return false;
    if (vendor != null && row.vendorName != vendor) return false;
    if (status != null && row.status != status) return false;
    if (duplicateOnly && !row.flag('is_duplicate')) return false;
    if (personalOnly && !row.flag('is_personal')) return false;
    if (flaggedOnly && !row.flag('is_flagged')) return false;
    if (risk == 'Under Review' && row.status != 'under_review') return false;
    if (risk == 'Critical' &&
        !row.flagReason.toLowerCase().contains('missing')) {
      return false;
    }
    if (risk == 'Warning' && !row.flag('is_flagged')) return false;
    return true;
  }
}

class TransactionFilters extends StatelessWidget {
  const TransactionFilters({
    super.key,
    required this.rows,
    required this.value,
    required this.onChanged,
  });

  final List<ExpenseTransaction> rows;
  final TransactionFilterState value;
  final ValueChanged<TransactionFilterState> onChanged;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  labelText:
                      'Search transaction ID, vendor, employee, or description',
                ),
                onChanged: (query) => onChanged(value.copyWith(query: query)),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _filter(
                    'Department',
                    _distinct(rows.map((row) => row.department)),
                    value.department,
                    (next) => onChanged(value.copyWith(
                      department: next,
                      clearDepartment: next == null,
                    )),
                  ),
                  _filter(
                    'Category',
                    _distinct(rows.map((row) => row.category)),
                    value.category,
                    (next) => onChanged(value.copyWith(
                        category: next, clearCategory: next == null)),
                  ),
                  _filter(
                    'Vendor',
                    _distinct(rows.map((row) => row.vendorName)),
                    value.vendor,
                    (next) => onChanged(value.copyWith(
                        vendor: next, clearVendor: next == null)),
                  ),
                  _filter(
                    'Status',
                    _distinct(rows.map((row) => row.status)),
                    value.status,
                    (next) => onChanged(value.copyWith(
                        status: next, clearStatus: next == null)),
                  ),
                  _filter(
                    'Risk',
                    const ['Under Review', 'Critical', 'Warning'],
                    value.risk,
                    (next) => onChanged(
                        value.copyWith(risk: next, clearRisk: next == null)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 14,
                children: [
                  FilterChip(
                    label: const Text('Duplicate only'),
                    selected: value.duplicateOnly,
                    onSelected: (checked) =>
                        onChanged(value.copyWith(duplicateOnly: checked)),
                  ),
                  FilterChip(
                    label: const Text('Personal expense only'),
                    selected: value.personalOnly,
                    onSelected: (checked) =>
                        onChanged(value.copyWith(personalOnly: checked)),
                  ),
                  FilterChip(
                    label: const Text('Flagged only'),
                    selected: value.flaggedOnly,
                    onSelected: (checked) =>
                        onChanged(value.copyWith(flaggedOnly: checked)),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  Widget _filter(
    String label,
    List<String> options,
    String? selected,
    ValueChanged<String?> onSelected,
  ) =>
      SizedBox(
        width: 184,
        child: DropdownButtonFormField<String?>(
          value: selected,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: [
            const DropdownMenuItem<String?>(value: null, child: Text('All')),
            ...options.map((option) =>
                DropdownMenuItem<String?>(value: option, child: Text(option))),
          ],
          onChanged: onSelected,
        ),
      );

  List<String> _distinct(Iterable<String> values) =>
      values.where((value) => value.isNotEmpty).toSet().toList()..sort();
}
