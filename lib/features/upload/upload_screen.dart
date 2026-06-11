import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/utils/file_picker_helper.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../core/widgets/page_header.dart';
import '../../providers/upload_provider.dart';
import 'widgets/processing_status_card.dart';
import 'widgets/upload_dropzone.dart';
import 'widgets/uploaded_file_card.dart';

class UploadScreen extends ConsumerWidget {
  const UploadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(uploadProvider);
    Future<void> browse() async {
      final file = await FilePickerHelper.pickFinanceFile();
      if (file != null) ref.read(uploadProvider.notifier).selectFile(file);
    }

    return LoadingOverlay(
      busy: state.busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            title: 'Upload Center',
            subtitle:
                'Process legacy April 2026 expenses into clean ERP-ready outputs.',
          ),
          const SizedBox(height: 18),
          UploadDropzone(onBrowse: browse),
          if (state.file != null) ...[
            const SizedBox(height: 12),
            UploadedFileCard(file: state.file!),
          ],
          if (state.error != null) ...[
            const SizedBox(height: 12),
            Text(state.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: state.busy
                    ? null
                    : ref.read(uploadProvider.notifier).uploadAndProcess,
                icon: const Icon(LucideIcons.wand2),
                label: const Text('Upload and process'),
              ),
              if (state.process != null)
                OutlinedButton.icon(
                  onPressed: () => context.go('/dashboard'),
                  icon: const Icon(LucideIcons.layoutDashboard),
                  label: const Text('View Dashboard'),
                ),
            ],
          ),
          const SizedBox(height: 18),
          ProcessingStatusCard(state: state),
          if (state.process != null) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(LucideIcons.badgeCheck),
                title: Text('${state.process!.rowsLoaded} rows loaded'),
                subtitle: Text(
                  '${state.process!.rowsExcluded} rows excluded from ${state.process!.rowsSource} source rows',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
