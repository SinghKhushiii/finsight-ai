import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../providers/insights_provider.dart';
import 'widgets/budget_table.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(insightsProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) =>
                EmptyState(title: 'Budget unavailable', body: '$error'),
            data: (data) => data == null
                ? const EmptyState(
                    title: 'No budget utilization',
                    body: 'Process a file first.')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PageHeader(
                        title: 'Budget Utilization',
                        subtitle:
                            'Approved non-duplicate spend against mapped ERP cost centers.',
                      ),
                      const SizedBox(height: 14),
                      BudgetTable(rows: data.budgetUtilisation),
                    ],
                  ),
          );
}
