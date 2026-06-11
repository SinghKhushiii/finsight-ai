import 'json_values.dart';

class ProcessResponse {
  const ProcessResponse({
    required this.jobId,
    required this.status,
    required this.rowsSource,
    required this.rowsLoaded,
    required this.rowsExcluded,
    required this.qualitySummary,
  });

  final String jobId;
  final String status;
  final int rowsSource;
  final int rowsLoaded;
  final int rowsExcluded;
  final Map<String, int> qualitySummary;

  factory ProcessResponse.fromJson(Map<String, dynamic> json) =>
      ProcessResponse(
        jobId: json['job_id'] as String,
        status: json['status'] as String,
        rowsSource: jsonInt(json['rows_source']),
        rowsLoaded: jsonInt(json['rows_loaded']),
        rowsExcluded: jsonInt(json['rows_excluded']),
        qualitySummary:
            Map<String, dynamic>.from(json['quality_summary'] as Map)
                .map((key, value) => MapEntry(key, jsonInt(value))),
      );
}
