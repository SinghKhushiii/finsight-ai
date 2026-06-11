import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/insights_provider.dart';
import 'widgets/ai_summary_card.dart';
import 'widgets/finance_chat_box.dart';
import 'widgets/recommendation_card.dart';

class AiInsightsScreen extends ConsumerWidget {
  const AiInsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insights = ref.watch(insightsProvider);
    final jobId = ref.watch(appStateProvider).activeJobId;
    return insights.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          EmptyState(title: 'AI insights unavailable', body: '$error'),
      data: (data) {
        if (data == null) {
          return const EmptyState(
              title: 'No insights yet', body: 'Upload finance data to begin.');
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(
              title: 'AI Insights',
              subtitle:
                  'Rule-based finance narration ready for later LLM integration.',
            ),
            const SizedBox(height: 14),
            AiSummaryCard(summary: data.aiSummary),
            const SizedBox(height: 12),
            Text('Recommendations',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final recommendation in data.recommendations)
              RecommendationCard(text: recommendation),
            const SizedBox(height: 12),
            if (jobId != null)
              FinanceChatBox(
                onAsk: (question) =>
                    ref.read(copilotServiceProvider).ask(jobId, question),
              ),
          ],
        );
      },
    );
  }
}
