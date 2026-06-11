import 'expense_transaction.dart';
import 'json_values.dart';

class CopilotAnswer {
  const CopilotAnswer({
    required this.answer,
    required this.matchedRows,
    required this.rows,
    required this.suggestions,
  });

  final String answer;
  final int matchedRows;
  final List<ExpenseTransaction> rows;
  final List<String> suggestions;

  factory CopilotAnswer.fromJson(Map<String, dynamic> json) => CopilotAnswer(
        answer: '${json['answer'] ?? ''}',
        matchedRows: jsonInt(json['matched_rows']),
        rows: (json['rows'] as List? ?? const [])
            .map((item) =>
                ExpenseTransaction(Map<String, dynamic>.from(item as Map)))
            .toList(),
        suggestions: (json['suggestions'] as List? ?? const [])
            .where((value) => value != null && '$value'.isNotEmpty)
            .map((value) => '$value')
            .toList(),
      );
}
