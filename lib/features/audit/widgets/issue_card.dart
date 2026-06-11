import 'package:flutter/material.dart';

import '../../../core/widgets/status_badge.dart';
import '../../../models/quality_issue.dart';

class IssueCard extends StatelessWidget {
  const IssueCard({super.key, required this.issue});
  final QualityIssue issue;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StatusBadge(label: issue.severity, severity: issue.severity),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(issue.issueType,
                          style: Theme.of(context).textTheme.titleMedium)),
                  Text(issue.txnId.isEmpty ? 'Source' : issue.txnId),
                ],
              ),
              const Divider(),
              Wrap(
                spacing: 18,
                runSpacing: 8,
                children: [
                  Text('Field: ${issue.field}'),
                  Text('Raw: ${issue.rawValue.isEmpty ? '-' : issue.rawValue}'),
                ],
              ),
              const SizedBox(height: 8),
              Text(issue.actionTaken),
            ],
          ),
        ),
      );
}
