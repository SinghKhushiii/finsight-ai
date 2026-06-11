import 'json_values.dart';

class QualityIssue {
  const QualityIssue({
    required this.txnId,
    required this.field,
    required this.issueType,
    required this.severity,
    required this.rawValue,
    required this.actionTaken,
  });

  final String txnId;
  final String field;
  final String issueType;
  final String severity;
  final String rawValue;
  final String actionTaken;

  factory QualityIssue.fromJson(Map<String, dynamic> json) => QualityIssue(
        txnId: '${json['txn_id'] ?? ''}',
        field: '${json['field'] ?? ''}',
        issueType: '${json['issue_type'] ?? ''}',
        severity: '${json['severity'] ?? ''}',
        rawValue: '${json['raw_value'] ?? ''}',
        actionTaken: '${json['action_taken'] ?? ''}',
      );
}

class QualityReport {
  const QualityReport({
    required this.totalRowsInSource,
    required this.rowsLoaded,
    required this.rowsExcluded,
    required this.issues,
    required this.summary,
  });

  final int totalRowsInSource;
  final int rowsLoaded;
  final int rowsExcluded;
  final List<QualityIssue> issues;
  final Map<String, int> summary;

  factory QualityReport.fromJson(Map<String, dynamic> json) => QualityReport(
        totalRowsInSource: jsonInt(json['total_rows_in_source']),
        rowsLoaded: jsonInt(json['rows_loaded']),
        rowsExcluded: jsonInt(json['rows_excluded']),
        issues: (json['issues'] as List)
            .map((item) =>
                QualityIssue.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList(),
        summary: Map<String, dynamic>.from(json['summary'] as Map)
            .map((key, value) => MapEntry(key, jsonInt(value))),
      );
}
