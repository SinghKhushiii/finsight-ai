import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../models/copilot_answer.dart';

class FinanceChatBox extends StatefulWidget {
  const FinanceChatBox({super.key, required this.onAsk});

  final Future<CopilotAnswer> Function(String question) onAsk;

  @override
  State<FinanceChatBox> createState() => _FinanceChatBoxState();
}

class _FinanceChatBoxState extends State<FinanceChatBox> {
  final controller = TextEditingController();
  final messages = <_ChatMessage>[];
  var asking = false;
  var prompts = List<String>.from(defaultPrompts);

  static const defaultPrompts = [
    'Which vendor has the highest spend?',
    'Show duplicate transactions',
    'Which department spent the most?',
    'What are the personal expenses?',
    'Why are transactions flagged?',
    'Summarize audit risks',
    'Which rows were excluded?',
    'What did I upload and what was cleaned?',
    'Which cost center has highest budget utilization?',
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Finance Copilot',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: prompts
                    .map((prompt) => ActionChip(
                          label: Text(prompt),
                          onPressed: asking ? null : () => _ask(prompt),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              Container(
                constraints:
                    const BoxConstraints(minHeight: 180, maxHeight: 360),
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: messages.isEmpty
                    ? const Center(
                        child: Text(
                          'Ask questions about this processed finance upload.',
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(10),
                        itemCount: messages.length,
                        itemBuilder: (context, index) =>
                            _MessageBubble(message: messages[index]),
                      ),
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final field = TextField(
                    controller: controller,
                    enabled: !asking,
                    decoration: InputDecoration(
                      hintText: asking
                          ? 'Copilot is searching this upload...'
                          : 'Ask your finance data anything...',
                    ),
                    onSubmitted: asking ? null : _ask,
                  );
                  final action = IconButton.filled(
                    tooltip: 'Ask',
                    onPressed: asking ? null : () => _ask(controller.text),
                    icon: asking
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(LucideIcons.send),
                  );
                  if (constraints.maxWidth < 390) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        field,
                        const SizedBox(height: 8),
                        Align(alignment: Alignment.centerRight, child: action),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: field),
                      const SizedBox(width: 8),
                      action,
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      );

  Future<void> _ask(String query) async {
    final question = query.trim();
    if (question.isEmpty || asking) return;

    final answerIndex = messages.length + 1;
    setState(() {
      asking = true;
      messages.add(_ChatMessage.user(question));
      messages.add(const _ChatMessage.bot('Searching the processed job...'));
      controller.clear();
    });

    try {
      final reply = await widget.onAsk(question);
      if (!mounted) return;
      setState(() {
        messages[answerIndex] = _ChatMessage.bot(reply.answer);
        if (reply.suggestions.isNotEmpty) {
          prompts = reply.suggestions;
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        messages[answerIndex] = _ChatMessage.bot('$error');
      });
    } finally {
      if (mounted) {
        setState(() => asking = false);
      }
    }
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) => Align(
        alignment: message.user ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 720),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: message.user
                ? Theme.of(context).colorScheme.primaryContainer
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: SelectableText(message.text),
        ),
      );
}

class _ChatMessage {
  const _ChatMessage({required this.user, required this.text});

  const _ChatMessage.user(String text) : this(user: true, text: text);
  const _ChatMessage.bot(String text) : this(user: false, text: text);

  final bool user;
  final String text;
}
