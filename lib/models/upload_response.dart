class UploadResponse {
  const UploadResponse({
    required this.jobId,
    required this.filename,
    required this.fileType,
    required this.status,
  });

  final String jobId;
  final String filename;
  final String fileType;
  final String status;

  factory UploadResponse.fromJson(Map<String, dynamic> json) => UploadResponse(
        jobId: json['job_id'] as String,
        filename: json['filename'] as String,
        fileType: json['file_type'] as String,
        status: json['status'] as String,
      );
}
