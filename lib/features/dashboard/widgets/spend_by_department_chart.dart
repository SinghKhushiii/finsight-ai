import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../models/department_budget.dart';

class SpendByDepartmentChart extends StatelessWidget {
  const SpendByDepartmentChart({super.key, required this.rows});
  final List<DepartmentSpend> rows;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Spend by Department',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              SizedBox(
                height: 250,
                child: BarChart(
                  BarChartData(
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final i = value.toInt();
                            return i >= rows.length
                                ? const SizedBox.shrink()
                                : SideTitleWidget(
                                    axisSide: meta.axisSide,
                                    child: Text(rows[i]
                                        .departmentName
                                        .substring(0, 3)));
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: [
                      for (var i = 0; i < rows.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(toY: rows[i].amountInr, width: 22)
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
