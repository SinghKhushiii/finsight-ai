import 'package:file_picker/file_picker.dart';

import 'api_service.dart';

class ReportService {
  const ReportService(this.api);

  final ApiService api;

  Future<void> saveReport({
    required String jobId,
    required String route,
    required String fileName,
  }) async {
    final bytes = await api.getBytes('$route/$jobId');
    await FilePicker.platform.saveFile(
      dialogTitle: 'Save $fileName',
      fileName: fileName,
      bytes: bytes,
    );
  }
}
