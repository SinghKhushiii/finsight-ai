import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../providers/app_state_provider.dart';
import 'widgets/report_download_card.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobId = ref.watch(appStateProvider).activeJobId;
    if (jobId == null) {
      return const EmptyState(
          title: 'No reports to download',
          body: 'Process a source file first.');
    }
    Future<void> save(String route, String fileName) async {
      try {
        await ref
            .read(reportServiceProvider)
            .saveReport(jobId: jobId, route: route, fileName: fileName);
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('$error')));
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageHeader(
          title: 'Reports',
          subtitle:
              'Download cleaned data and migration audit artifacts from FastAPI.',
        ),
        const SizedBox(height: 14),
        ReportDownloadCard(
          title: 'cleaned_expenses.csv',
          description: 'ERP-ready cleaned transaction output.',
          onDownload: () =>
              save('/download/cleaned-csv', 'cleaned_expenses.csv'),
        ),
        ReportDownloadCard(
          title: 'quality_report.json',
          description: 'Field-level issues and row exclusion summary.',
          onDownload: () =>
              save('/download/quality-report', 'quality_report.json'),
        ),
        ReportDownloadCard(
          title: 'ai_classification_output.csv',
          description: 'Rule-based category labels, confidence, and reasoning.',
          onDownload: () => save('/download/classification-output',
              'ai_classification_output.csv'),
        ),
        ReportDownloadCard(
          title: 'audit_summary.json',
          description: 'Audit counts and risk amount totals.',
          onDownload: () =>
              save('/download/audit-summary', 'audit_summary.json'),
        ),
      ],
    );
  }
}
