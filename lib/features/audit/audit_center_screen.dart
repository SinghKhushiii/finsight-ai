import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/responsive_layout.dart';
import '../../models/quality_issue.dart';
import '../../providers/quality_report_provider.dart';
import 'widgets/issue_card.dart';
import 'widgets/issue_summary_card.dart';

class AuditCenterScreen extends ConsumerStatefulWidget {
  const AuditCenterScreen({super.key});

  @override
  ConsumerState<AuditCenterScreen> createState() => _AuditCenterScreenState();
}

class _AuditCenterScreenState extends ConsumerState<AuditCenterScreen> {
  String? severity;
  String? field;
  String? issueType;

  @override
  Widget build(BuildContext context) => ref.watch(qualityReportProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            EmptyState(title: 'Audit unavailable', body: '$error'),
        data: (report) {
          if (report == null) {
            return const EmptyState(
                title: 'No audit report',
                body: 'Process a file to generate issues.');
          }
          final issues = report.issues.where(_matches).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Audit Center',
                subtitle:
                    '${report.totalRowsInSource} source rows, ${report.rowsLoaded} loaded, ${report.rowsExcluded} excluded.',
              ),
              const SizedBox(height: 14),
              ResponsiveGrid(
                children: [
                  IssueSummaryCard(
                      label: 'CRITICAL',
                      count: report.summary['CRITICAL'] ?? 0),
                  IssueSummaryCard(
                      label: 'WARNING', count: report.summary['WARNING'] ?? 0),
                  IssueSummaryCard(
                      label: 'INFO', count: report.summary['INFO'] ?? 0),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _dropdown(
                          'Severity',
                          _values(report.issues.map((issue) => issue.severity)),
                          severity,
                          (next) => setState(() => severity = next)),
                      _dropdown(
                          'Field',
                          _values(report.issues.map((issue) => issue.field)),
                          field,
                          (next) => setState(() => field = next)),
                      _dropdown(
                          'Issue type',
                          _values(
                              report.issues.map((issue) => issue.issueType)),
                          issueType,
                          (next) => setState(() => issueType = next)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (final group in const ['CRITICAL', 'WARNING', 'INFO']) ...[
                if (issues.any((issue) => issue.severity == group))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(group,
                        style: Theme.of(context).textTheme.titleLarge),
                  ),
                for (final issue
                    in issues.where((issue) => issue.severity == group))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: IssueCard(issue: issue),
                  ),
              ],
            ],
          );
        },
      );

  bool _matches(QualityIssue issue) =>
      (severity == null || severity == issue.severity) &&
      (field == null || field == issue.field) &&
      (issueType == null || issueType == issue.issueType);

  List<String> _values(Iterable<String> items) =>
      items.toSet().toList()..sort();

  Widget _dropdown(String label, List<String> items, String? selected,
          ValueChanged<String?> onChanged) =>
      SizedBox(
        width: 210,
        child: DropdownButtonFormField<String?>(
          value: selected,
          decoration: InputDecoration(labelText: label),
          items: [
            const DropdownMenuItem<String?>(value: null, child: Text('All')),
            ...items.map((item) =>
                DropdownMenuItem<String?>(value: item, child: Text(item))),
          ],
          onChanged: onChanged,
        ),
      );
}
