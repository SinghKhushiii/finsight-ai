import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/api_constants.dart';
import '../models/process_response.dart';
import '../services/api_service.dart';
import '../services/copilot_service.dart';
import '../services/insights_service.dart';
import '../services/report_service.dart';
import '../services/transaction_service.dart';
import '../services/upload_service.dart';

class AppState {
  const AppState({
    this.demoAuthenticated = false,
    this.activeJobId,
    this.lastProcess,
    this.apiBaseUrl = ApiConstants.defaultBaseUrl,
    this.themeMode = ThemeMode.light,
  });

  final bool demoAuthenticated;
  final String? activeJobId;
  final ProcessResponse? lastProcess;
  final String apiBaseUrl;
  final ThemeMode themeMode;

  AppState copyWith({
    bool? demoAuthenticated,
    String? activeJobId,
    ProcessResponse? lastProcess,
    String? apiBaseUrl,
    ThemeMode? themeMode,
  }) =>
      AppState(
        demoAuthenticated: demoAuthenticated ?? this.demoAuthenticated,
        activeJobId: activeJobId ?? this.activeJobId,
        lastProcess: lastProcess ?? this.lastProcess,
        apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
        themeMode: themeMode ?? this.themeMode,
      );
}

class AppStateController extends StateNotifier<AppState> {
  AppStateController() : super(const AppState());

  void demoLogin() => state = state.copyWith(demoAuthenticated: true);

  void activateJob(String jobId, ProcessResponse process) =>
      state = state.copyWith(activeJobId: jobId, lastProcess: process);

  void setApiBaseUrl(String url) {
    final value = url.trim().replaceFirst(RegExp(r'/$'), '');
    if (value.isNotEmpty) state = state.copyWith(apiBaseUrl: value);
  }

  void setThemeMode(bool darkMode) => state =
      state.copyWith(themeMode: darkMode ? ThemeMode.dark : ThemeMode.light);
}

final appStateProvider = StateNotifierProvider<AppStateController, AppState>(
    (ref) => AppStateController());
final apiServiceProvider =
    Provider((ref) => ApiService(ref.watch(appStateProvider).apiBaseUrl));
final uploadServiceProvider =
    Provider((ref) => UploadService(ref.watch(apiServiceProvider)));
final insightsServiceProvider =
    Provider((ref) => InsightsService(ref.watch(apiServiceProvider)));
final copilotServiceProvider =
    Provider((ref) => CopilotService(ref.watch(apiServiceProvider)));
final transactionServiceProvider =
    Provider((ref) => TransactionService(ref.watch(apiServiceProvider)));
final reportServiceProvider =
    Provider((ref) => ReportService(ref.watch(apiServiceProvider)));
