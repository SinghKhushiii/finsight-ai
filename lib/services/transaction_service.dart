import '../models/expense_transaction.dart';
import 'api_service.dart';

class TransactionPage {
  const TransactionPage({required this.total, required this.rows});
  final int total;
  final List<ExpenseTransaction> rows;
}

class TransactionService {
  const TransactionService(this.api);

  final ApiService api;

  Future<TransactionPage> fetch(String jobId,
      {int page = 1, int pageSize = 500}) async {
    final json = await api.getJson('/transactions/$jobId', {
      'page': '$page',
      'page_size': '$pageSize',
    });
    return TransactionPage(
      total: (json['total'] as num).toInt(),
      rows: (json['rows'] as List)
          .map((item) =>
              ExpenseTransaction(Map<String, dynamic>.from(item as Map)))
          .toList(),
    );
  }
}
