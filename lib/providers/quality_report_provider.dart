import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/quality_issue.dart';
import 'app_state_provider.dart';

final qualityReportProvider = FutureProvider<QualityReport?>((ref) async {
  final jobId = ref.watch(appStateProvider).activeJobId;
  if (jobId == null) return null;
  final json =
      await ref.watch(apiServiceProvider).getJson('/quality-report/$jobId');
  return QualityReport.fromJson(json);
});
