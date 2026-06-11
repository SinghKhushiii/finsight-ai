import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_strings.dart';
import '../models/process_response.dart';
import '../models/upload_response.dart';
import 'app_state_provider.dart';
import 'insights_provider.dart';
import 'quality_report_provider.dart';
import 'transactions_provider.dart';

class UploadState {
  const UploadState({
    this.file,
    this.upload,
    this.process,
    this.completedSteps = 0,
    this.busy = false,
    this.error,
  });

  final PlatformFile? file;
  final UploadResponse? upload;
  final ProcessResponse? process;
  final int completedSteps;
  final bool busy;
  final String? error;

  double get progress => completedSteps / AppStrings.processingSteps.length;

  UploadState copyWith({
    PlatformFile? file,
    UploadResponse? upload,
    ProcessResponse? process,
    int? completedSteps,
    bool? busy,
    String? error,
    bool clearError = false,
  }) =>
      UploadState(
        file: file ?? this.file,
        upload: upload ?? this.upload,
        process: process ?? this.process,
        completedSteps: completedSteps ?? this.completedSteps,
        busy: busy ?? this.busy,
        error: clearError ? null : error ?? this.error,
      );
}

class UploadController extends StateNotifier<UploadState> {
  UploadController(this.ref) : super(const UploadState());
  final Ref ref;

  void selectFile(PlatformFile file) =>
      state = state.copyWith(file: file, completedSteps: 0, clearError: true);

  Future<void> uploadAndProcess() async {
    final file = state.file;
    if (file == null) {
      state = state.copyWith(error: 'Select a CSV, Excel, or PDF file first.');
      return;
    }
    state = state.copyWith(busy: true, completedSteps: 1, clearError: true);
    try {
      final upload = await ref.read(uploadServiceProvider).upload(file);
      state = state.copyWith(upload: upload, completedSteps: 2);
      final process =
          await ref.read(uploadServiceProvider).process(upload.jobId);
      state = state.copyWith(
        process: process,
        completedSteps: AppStrings.processingSteps.length,
        busy: false,
      );
      ref.read(appStateProvider.notifier).activateJob(upload.jobId, process);
      ref.invalidate(insightsProvider);
      ref.invalidate(transactionsProvider);
      ref.invalidate(qualityReportProvider);
      await Future.wait([
        ref.read(insightsProvider.future),
        ref.read(transactionsProvider.future),
        ref.read(qualityReportProvider.future),
      ]);
    } catch (error) {
      state = state.copyWith(busy: false, error: '$error');
    }
  }
}

final uploadProvider = StateNotifierProvider<UploadController, UploadState>(
    (ref) => UploadController(ref));
