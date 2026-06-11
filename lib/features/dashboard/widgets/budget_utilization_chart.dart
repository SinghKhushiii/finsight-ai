import 'package:flutter/material.dart';

import '../../../models/department_budget.dart';

class BudgetUtilizationChart extends StatelessWidget {
  const BudgetUtilizationChart({super.key, required this.rows});
  final List<DepartmentBudget> rows;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Budget Utilization',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 14),
              for (final row in rows) ...[
                Row(
                  children: [
                    SizedBox(width: 108, child: Text(row.costCenter)),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: (row.utilisationPct / 100).clamp(0, 1),
                        minHeight: 10,
                        color: row.utilisationPct > 100
                            ? Colors.red
                            : row.utilisationPct > 80
                                ? Colors.orange
                                : null,
                      ),
                    ),
                    SizedBox(
                        width: 72,
                        child:
                            Text('${row.utilisationPct.toStringAsFixed(1)}%')),
                  ],
                ),
                const SizedBox(height: 13),
              ],
            ],
          ),
        ),
      );
}
