import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/widgets/page_header.dart';
import '../../providers/app_state_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController api;

  @override
  void initState() {
    super.initState();
    api = TextEditingController(text: ref.read(appStateProvider).apiBaseUrl);
  }

  @override
  void dispose() {
    api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageHeader(
          title: 'Settings',
          subtitle: 'Connection and future processing integration settings.',
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('API base URL',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final save = IconButton.filled(
                      tooltip: 'Save API URL',
                      onPressed: () => ref
                          .read(appStateProvider.notifier)
                          .setApiBaseUrl(api.text),
                      icon: const Icon(LucideIcons.save),
                    );
                    if (constraints.maxWidth < 380) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(controller: api),
                          const SizedBox(height: 8),
                          Align(alignment: Alignment.centerRight, child: save),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: TextField(controller: api)),
                        const SizedBox(width: 8),
                        save,
                      ],
                    );
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Dark theme'),
                  value: state.themeMode == ThemeMode.dark,
                  onChanged: ref.read(appStateProvider.notifier).setThemeMode,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        const _PlaceholderSetting(
          icon: LucideIcons.slidersHorizontal,
          title: 'Processing options',
          body:
              'Date heuristics, duplicate thresholds, and source schema profiles.',
        ),
        const _PlaceholderSetting(
          icon: LucideIcons.keyRound,
          title: 'LLM API key',
          body:
              'Reserved for OpenAI, Claude, or Gemini classification extensions.',
        ),
        const _PlaceholderSetting(
          icon: LucideIcons.fileText,
          title: 'OCR integration',
          body: 'Reserved for PDF receipt and table extraction providers.',
        ),
      ],
    );
  }
}

class _PlaceholderSetting extends StatelessWidget {
  const _PlaceholderSetting(
      {required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
            leading: Icon(icon), title: Text(title), subtitle: Text(body)),
      );
}
