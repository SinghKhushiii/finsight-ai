import '../models/copilot_answer.dart';
import 'api_service.dart';

class CopilotService {
  const CopilotService(this.api);

  final ApiService api;

  Future<CopilotAnswer> ask(String jobId, String question) async =>
      CopilotAnswer.fromJson(await api.postJson(
        '/copilot/$jobId/ask',
        {'question': question},
      ));
}
