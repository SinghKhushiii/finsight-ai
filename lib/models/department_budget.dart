import 'json_values.dart';

class DepartmentSpend {
  const DepartmentSpend(
      {required this.departmentName, required this.amountInr});

  final String departmentName;
  final double amountInr;

  factory DepartmentSpend.fromJson(Map<String, dynamic> json) =>
      DepartmentSpend(
        departmentName: '${json['department_name'] ?? ''}',
        amountInr: jsonDouble(json['amount_inr']),
      );
}

class DepartmentBudget {
  const DepartmentBudget({
    required this.costCenter,
    required this.departmentName,
    required this.annualBudgetInr,
    required this.approvedSpendInr,
    required this.remainingBudgetInr,
    required this.utilisationPct,
  });

  final String costCenter;
  final String departmentName;
  final double annualBudgetInr;
  final double approvedSpendInr;
  final double remainingBudgetInr;
  final double utilisationPct;

  factory DepartmentBudget.fromJson(Map<String, dynamic> json) =>
      DepartmentBudget(
        costCenter: '${json['cost_center'] ?? ''}',
        departmentName: '${json['department_name'] ?? ''}',
        annualBudgetInr: jsonDouble(json['annual_budget_inr']),
        approvedSpendInr: jsonDouble(json['approved_spend_inr']),
        remainingBudgetInr: jsonDouble(json['remaining_budget_inr']),
        utilisationPct: jsonDouble(json['utilisation_pct']),
      );
}
