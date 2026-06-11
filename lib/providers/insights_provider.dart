import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/insight_response.dart';
import 'app_state_provider.dart';

final insightsProvider = FutureProvider<InsightResponse?>((ref) async {
  final jobId = ref.watch(appStateProvider).activeJobId;
  if (jobId == null) return null;
  return ref.watch(insightsServiceProvider).fetch(jobId);
});
