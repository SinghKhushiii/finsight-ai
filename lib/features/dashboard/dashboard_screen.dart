import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/metric_card.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/responsive_layout.dart';
import '../../models/insight_response.dart';
import '../../providers/insights_provider.dart';
import 'widgets/budget_utilization_chart.dart';
import 'widgets/spend_by_category_chart.dart';
import 'widgets/spend_by_department_chart.dart';
import 'widgets/vendor_spend_chart.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(insightsProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) =>
                EmptyState(title: 'Dashboard unavailable', body: '$error'),
            data: (insights) => insights == null
                ? EmptyState(
                    title: 'No finance job selected',
                    body: AppStrings.noJob,
                    action: FilledButton(
                      onPressed: () => context.go('/upload'),
                      child: const Text('Upload data'),
                    ),
                  )
                : _DashboardBody(insights: insights),
          );
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.insights});
  final InsightResponse insights;

  @override
  Widget build(BuildContext context) {
    final summary = insights.summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageHeader(
          title: 'Dashboard',
          subtitle:
              'Live migration assessment from the last processed finance file.',
        ),
        const SizedBox(height: 18),
        ResponsiveGrid(
          children: [
            MetricCard(
                label: 'Total Spend INR',
                value: CurrencyFormatter.compactInr(summary.totalSpendInr),
                icon: LucideIcons.indianRupee),
            MetricCard(
                label: 'Approved Spend INR',
                value: CurrencyFormatter.compactInr(summary.approvedSpendInr),
                icon: LucideIcons.badgeCheck,
                color: AppColors.teal),
            MetricCard(
                label: 'Flagged Amount INR',
                value: CurrencyFormatter.compactInr(summary.flaggedAmountInr),
                icon: LucideIcons.flag,
                color: AppColors.amber),
            MetricCard(
                label: 'Duplicate Risk INR',
                value: CurrencyFormatter.compactInr(summary.duplicateAmountInr),
                icon: LucideIcons.copyCheck,
                color: AppColors.violet),
            MetricCard(
                label: 'Personal Expense INR',
                value: CurrencyFormatter.compactInr(
                    summary.personalExpenseAmountInr),
                icon: LucideIcons.userX,
                color: AppColors.danger),
            MetricCard(
                label: 'Rows Processed',
                value: '${summary.rowsProcessed}',
                detail: '${summary.rowsExcluded} excluded',
                icon: LucideIcons.rows),
            MetricCard(
                label: 'Rows Loaded',
                value: '${summary.rowsLoaded}',
                icon: LucideIcons.database),
            MetricCard(
                label: 'Data Quality Score',
                value: '${summary.dataQualityScore}%',
                detail: '${summary.criticalIssues} critical issues',
                icon: LucideIcons.shieldCheck),
          ],
        ),
        const SizedBox(height: 14),
        ResponsiveGrid(
          minWidth: 310,
          children: [
            MetricCard(
                label: 'Highest Vendor',
                value: summary.highestSpendVendor,
                icon: LucideIcons.building2),
            MetricCard(
                label: 'Highest Department',
                value: summary.highestSpendDepartment,
                icon: LucideIcons.users),
            MetricCard(
                label: 'Duplicate Transactions',
                value: '${summary.duplicateTransactions}',
                icon: LucideIcons.copy),
            MetricCard(
                label: 'Personal Expenses',
                value: '${summary.personalExpenses}',
                icon: LucideIcons.userMinus),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final split = constraints.maxWidth > 900;
            final charts = [
              SpendByCategoryChart(rows: insights.spendByCategory),
              SpendByDepartmentChart(rows: insights.spendByDepartment),
              VendorSpendChart(rows: insights.vendorSpend),
              BudgetUtilizationChart(rows: insights.budgetUtilisation),
            ];
            return split
                ? GridView.count(
                    crossAxisCount: 2,
                    childAspectRatio: 1.42,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: charts,
                  )
                : Column(
                    children: charts
                        .map((chart) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: chart))
                        .toList());
          },
        ),
      ],
    );
  }
}
