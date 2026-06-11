import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/transaction_service.dart';
import 'app_state_provider.dart';

final transactionsProvider = FutureProvider<TransactionPage?>((ref) async {
  final jobId = ref.watch(appStateProvider).activeJobId;
  if (jobId == null) return null;
  return ref.watch(transactionServiceProvider).fetch(jobId);
});
