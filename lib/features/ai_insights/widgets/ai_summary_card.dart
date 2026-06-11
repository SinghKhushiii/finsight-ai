import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AiSummaryCard extends StatelessWidget {
  const AiSummaryCard({super.key, required this.summary});
  final String summary;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(LucideIcons.sparkles,
                  color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(summary,
                      style: Theme.of(context).textTheme.titleMedium)),
            ],
          ),
        ),
      );
}
