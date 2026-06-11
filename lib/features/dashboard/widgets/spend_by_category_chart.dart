import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../models/category_spend.dart';

class SpendByCategoryChart extends StatelessWidget {
  const SpendByCategoryChart({super.key, required this.rows});
  final List<CategorySpend> rows;

  @override
  Widget build(BuildContext context) => _ChartFrame(
        title: 'Spend by Category',
        child: PieChart(
          PieChartData(
            sectionsSpace: 2,
            centerSpaceRadius: 34,
            sections: [
              for (var i = 0; i < rows.length; i++)
                PieChartSectionData(
                  value: rows[i].amountInr.abs(),
                  title: CurrencyFormatter.compactInr(rows[i].amountInr),
                  radius: 64,
                  color: Colors.primaries[i % Colors.primaries.length].shade400,
                  titleStyle:
                      const TextStyle(color: Colors.white, fontSize: 10),
                ),
            ],
          ),
        ),
      );
}

class _ChartFrame extends StatelessWidget {
  const _ChartFrame({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              SizedBox(height: 250, child: child),
            ],
          ),
        ),
      );
}
