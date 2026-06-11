import '../models/insight_response.dart';
import 'api_service.dart';

class InsightsService {
  const InsightsService(this.api);

  final ApiService api;

  Future<InsightResponse> fetch(String jobId) async =>
      InsightResponse.fromJson(await api.getJson('/insights/$jobId'));
}
