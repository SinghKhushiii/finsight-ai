import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class UploadDropzone extends StatelessWidget {
  const UploadDropzone({super.key, required this.onBrowse});
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => DottedBorder(
          borderType: BorderType.RRect,
          radius: const Radius.circular(8),
          color: Theme.of(context).colorScheme.primary,
          dashPattern: const [7, 4],
          child: InkWell(
            onTap: onBrowse,
            child: SizedBox(
              width: double.infinity,
              height: constraints.maxWidth < 430 ? 218 : 236,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.fileUp,
                        size: constraints.maxWidth < 430 ? 38 : 44,
                        color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 12),
                    Text(
                      'Drop CSV, Excel, or PDF expense data here',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    const Text('or choose a file from this device',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: onBrowse,
                      icon: const Icon(LucideIcons.folderOpen),
                      label: const Text('Browse file'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
