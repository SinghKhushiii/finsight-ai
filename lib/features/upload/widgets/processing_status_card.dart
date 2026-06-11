import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/constants/app_strings.dart';
import '../../../providers/upload_provider.dart';

class ProcessingStatusCard extends StatelessWidget {
  const ProcessingStatusCard({super.key, required this.state});
  final UploadState state;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(LucideIcons.activity),
                  const SizedBox(width: 8),
                  Text('Processing status',
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 14),
              LinearProgressIndicator(
                  value: state.progress == 0 ? null : state.progress),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < AppStrings.processingSteps.length; i++)
                    Chip(
                      avatar: Icon(
                        i < state.completedSteps
                            ? LucideIcons.checkCircle2
                            : LucideIcons.circle,
                        size: 16,
                      ),
                      label: Text(AppStrings.processingSteps[i]),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
}
