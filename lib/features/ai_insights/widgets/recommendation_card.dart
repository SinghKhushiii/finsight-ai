import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class RecommendationCard extends StatelessWidget {
  const RecommendationCard({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: const Icon(LucideIcons.alertCircle),
          title: Text(text),
        ),
      );
}
