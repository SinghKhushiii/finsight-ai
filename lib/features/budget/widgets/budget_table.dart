import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../models/department_budget.dart';

class BudgetTable extends StatelessWidget {
  const BudgetTable({super.key, required this.rows});
  final List<DepartmentBudget> rows;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 720) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children:
                      rows.map((row) => _MobileBudgetRow(row: row)).toList(),
                ),
              ),
            );
          }
          return Card(
            child: SizedBox(
              height: 430,
              child: DataTable2(
                minWidth: 940,
                columns: const [
                  DataColumn(label: Text('Cost Center')),
                  DataColumn(label: Text('Department')),
                  DataColumn(label: Text('Annual Budget INR')),
                  DataColumn(label: Text('Approved Spend INR')),
                  DataColumn(label: Text('Remaining Budget INR')),
                  DataColumn(label: Text('Utilization')),
                ],
                rows: rows
                    .map(
                      (row) => DataRow(
                        cells: [
                          DataCell(Text(row.costCenter)),
                          DataCell(Text(row.departmentName)),
                          DataCell(
                              Text(CurrencyFormatter.inr(row.annualBudgetInr))),
                          DataCell(Text(
                              CurrencyFormatter.inr(row.approvedSpendInr))),
                          DataCell(Text(
                              CurrencyFormatter.inr(row.remainingBudgetInr))),
                          DataCell(
                            Row(
                              children: [
                                Expanded(child: _BudgetProgress(row: row)),
                                const SizedBox(width: 8),
                                Text(
                                    '${row.utilisationPct.toStringAsFixed(1)}%'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          );
        },
      );
}

class _MobileBudgetRow extends StatelessWidget {
  const _MobileBudgetRow({required this.row});
  final DepartmentBudget row;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).dividerColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${row.costCenter} | ${row.departmentName}',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    Text('${row.utilisationPct.toStringAsFixed(1)}%'),
                  ],
                ),
                const SizedBox(height: 8),
                _BudgetProgress(row: row),
                const SizedBox(height: 8),
                Text('Approved ${CurrencyFormatter.inr(row.approvedSpendInr)}',
                    style: Theme.of(context).textTheme.bodySmall),
                Text(
                    'Remaining ${CurrencyFormatter.inr(row.remainingBudgetInr)}',
                    style: Theme.of(context).textTheme.bodySmall),
                Text('Annual ${CurrencyFormatter.inr(row.annualBudgetInr)}',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      );
}

class _BudgetProgress extends StatelessWidget {
  const _BudgetProgress({required this.row});
  final DepartmentBudget row;

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
        value: (row.utilisationPct / 100).clamp(0, 1),
        minHeight: 10,
        color: row.utilisationPct > 100
            ? Colors.red
            : row.utilisationPct > 80
                ? Colors.orange
                : null,
      );
}
