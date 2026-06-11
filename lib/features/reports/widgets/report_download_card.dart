import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ReportDownloadCard extends StatelessWidget {
  const ReportDownloadCard({
    super.key,
    required this.title,
    required this.description,
    required this.onDownload,
  });

  final String title;
  final String description;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: const Icon(LucideIcons.fileDown),
          title: Text(title),
          subtitle: Text(description),
          trailing: IconButton.filledTonal(
            tooltip: 'Download $title',
            onPressed: onDownload,
            icon: const Icon(LucideIcons.download),
          ),
        ),
      );
}
