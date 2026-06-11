import 'package:file_picker/file_picker.dart';

import '../models/process_response.dart';
import '../models/upload_response.dart';
import 'api_service.dart';

class UploadService {
  const UploadService(this.api);

  final ApiService api;

  Future<UploadResponse> upload(PlatformFile file) async =>
      UploadResponse.fromJson(await api.uploadFile(file));

  Future<ProcessResponse> process(String jobId) async =>
      ProcessResponse.fromJson(await api.postJson('/process/$jobId'));
}
