import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, this.severity});
  final String label;
  final String? severity;

  @override
  Widget build(BuildContext context) {
    final tone = _tone(label, severity);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: tone.withValues(alpha: .13),
          borderRadius: BorderRadius.circular(6)),
      child: Text(
        label.replaceAll('_', ' '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: tone),
      ),
    );
  }

  Color _tone(String value, String? severity) {
    final key = '${severity ?? ''} $value'.toLowerCase();
    if (key.contains('critical') ||
        key.contains('reject') ||
        key.contains('personal')) {
      return AppColors.danger;
    }
    if (key.contains('warning') ||
        key.contains('review') ||
        key.contains('duplicate')) {
      return AppColors.amber;
    }
    if (key.contains('approved')) return AppColors.teal;
    return AppColors.accent;
  }
}
