import 'category_spend.dart';
import 'department_budget.dart';
import 'json_values.dart';
import 'risky_transaction.dart';
import 'vendor_spend.dart';

class InsightSummary {
  const InsightSummary({
    required this.totalSpendInr,
    required this.approvedSpendInr,
    required this.flaggedAmountInr,
    required this.duplicateAmountInr,
    required this.personalExpenseAmountInr,
    required this.rowsProcessed,
    required this.rowsLoaded,
    required this.rowsExcluded,
    required this.dataQualityScore,
    required this.criticalIssues,
    required this.warningIssues,
    required this.infoIssues,
    required this.duplicateTransactions,
    required this.personalExpenses,
    required this.highestSpendVendor,
    required this.highestSpendDepartment,
  });

  final double totalSpendInr;
  final double approvedSpendInr;
  final double flaggedAmountInr;
  final double duplicateAmountInr;
  final double personalExpenseAmountInr;
  final int rowsProcessed;
  final int rowsLoaded;
  final int rowsExcluded;
  final double dataQualityScore;
  final int criticalIssues;
  final int warningIssues;
  final int infoIssues;
  final int duplicateTransactions;
  final int personalExpenses;
  final String highestSpendVendor;
  final String highestSpendDepartment;

  factory InsightSummary.fromJson(Map<String, dynamic> json) => InsightSummary(
        totalSpendInr: jsonDouble(json['total_spend_inr']),
        approvedSpendInr: jsonDouble(json['approved_spend_inr']),
        flaggedAmountInr: jsonDouble(json['flagged_amount_inr']),
        duplicateAmountInr: jsonDouble(json['duplicate_amount_inr']),
        personalExpenseAmountInr:
            jsonDouble(json['personal_expense_amount_inr']),
        rowsProcessed: jsonInt(json['rows_processed']),
        rowsLoaded: jsonInt(json['rows_loaded']),
        rowsExcluded: jsonInt(json['rows_excluded']),
        dataQualityScore: jsonDouble(json['data_quality_score']),
        criticalIssues: jsonInt(json['critical_issues']),
        warningIssues: jsonInt(json['warning_issues']),
        infoIssues: jsonInt(json['info_issues']),
        duplicateTransactions: jsonInt(json['duplicate_transactions']),
        personalExpenses: jsonInt(json['personal_expenses']),
        highestSpendVendor: '${json['highest_spend_vendor'] ?? ''}',
        highestSpendDepartment: '${json['highest_spend_department'] ?? ''}',
      );
}

class InsightResponse {
  const InsightResponse({
    required this.summary,
    required this.spendByCategory,
    required this.spendByDepartment,
    required this.vendorSpend,
    required this.budgetUtilisation,
    required this.topRiskyTransactions,
    required this.aiSummary,
    required this.recommendations,
  });

  final InsightSummary summary;
  final List<CategorySpend> spendByCategory;
  final List<DepartmentSpend> spendByDepartment;
  final List<VendorSpend> vendorSpend;
  final List<DepartmentBudget> budgetUtilisation;
  final List<RiskyTransaction> topRiskyTransactions;
  final String aiSummary;
  final List<String> recommendations;

  factory InsightResponse.fromJson(Map<String, dynamic> json) =>
      InsightResponse(
        summary: InsightSummary.fromJson(
            Map<String, dynamic>.from(json['summary'] as Map)),
        spendByCategory: (json['spend_by_category'] as List)
            .map((item) =>
                CategorySpend.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList(),
        spendByDepartment: (json['spend_by_department'] as List)
            .map((item) => DepartmentSpend.fromJson(
                Map<String, dynamic>.from(item as Map)))
            .toList(),
        vendorSpend: (json['vendor_spend'] as List)
            .map((item) =>
                VendorSpend.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList(),
        budgetUtilisation: (json['budget_utilisation'] as List)
            .map((item) => DepartmentBudget.fromJson(
                Map<String, dynamic>.from(item as Map)))
            .toList(),
        topRiskyTransactions: (json['top_risky_transactions'] as List)
            .map((item) => RiskyTransaction.fromJson(
                Map<String, dynamic>.from(item as Map)))
            .toList(),
        aiSummary: '${json['ai_summary'] ?? ''}',
        recommendations: (json['recommendations'] as List? ?? const [])
            .where((value) => value != null && '$value'.isNotEmpty)
            .map((value) => '$value')
            .toList(),
      );
}
