import 'package:flutter/material.dart';

import '../../../core/widgets/status_badge.dart';

class IssueSummaryCard extends StatelessWidget {
  const IssueSummaryCard({super.key, required this.label, required this.count});
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              StatusBadge(label: label, severity: label),
              const Spacer(),
              Text('$count', style: Theme.of(context).textTheme.headlineSmall),
            ],
          ),
        ),
      );
}
