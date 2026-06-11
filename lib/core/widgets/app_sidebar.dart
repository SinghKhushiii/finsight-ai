import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../constants/app_colors.dart';

class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key});

  static const entries = [
    _NavEntry('Dashboard', '/dashboard', LucideIcons.layoutDashboard),
    _NavEntry('Upload Center', '/upload', LucideIcons.uploadCloud),
    _NavEntry('Transactions', '/transactions', LucideIcons.rows),
    _NavEntry('Audit Center', '/audit', LucideIcons.shieldAlert),
    _NavEntry('AI Insights', '/insights', LucideIcons.sparkles),
    _NavEntry('Vendors', '/vendors', LucideIcons.building2),
    _NavEntry('Budget', '/budget', LucideIcons.wallet),
    _NavEntry('Reports', '/reports', LucideIcons.fileDown),
    _NavEntry('Settings', '/settings', LucideIcons.settings2),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    return ColoredBox(
      color: AppColors.ink,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ListTile(
                textColor: Colors.white,
                iconColor: Colors.white,
                leading: Icon(LucideIcons.search),
                title: Text('FinSight AI',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('April 2026 migration',
                    style: TextStyle(color: Colors.white60)),
              ),
              const SizedBox(height: 14),
              for (final entry in entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Tooltip(
                    message: entry.label,
                    child: ListTile(
                      dense: true,
                      selected: location == entry.route,
                      selectedTileColor: Colors.white.withValues(alpha: .12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      textColor: Colors.white70,
                      selectedColor: Colors.white,
                      iconColor: Colors.white70,
                      leading: Icon(entry.icon, size: 20),
                      title: Text(entry.label),
                      onTap: () {
                        Navigator.maybePop(context);
                        context.go(entry.route);
                      },
                    ),
                  ),
                ),
              const Spacer(),
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'File-backed finance review',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavEntry {
  const _NavEntry(this.label, this.route, this.icon);
  final String label;
  final String route;
  final IconData icon;
}
