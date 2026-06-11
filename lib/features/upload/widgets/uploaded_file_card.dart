import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class UploadedFileCard extends StatelessWidget {
  const UploadedFileCard({super.key, required this.file});
  final PlatformFile file;

  @override
  Widget build(BuildContext context) {
    final extension = file.extension?.toUpperCase() ?? 'FILE';
    return Card(
      child: ListTile(
        leading: const Icon(LucideIcons.fileSpreadsheet),
        title: Text(file.name),
        subtitle:
            Text('$extension • ${(file.size / 1024).toStringAsFixed(1)} KB'),
      ),
    );
  }
}
