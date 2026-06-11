import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/app_sidebar.dart';
import '../features/ai_insights/ai_insights_screen.dart';
import '../features/audit/audit_center_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/budget/budget_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/transactions/transactions_screen.dart';
import '../features/upload/upload_screen.dart';
import '../features/vendors/vendors_screen.dart';

final finSightRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        _route('/dashboard', const DashboardScreen()),
        _route('/upload', const UploadScreen()),
        _route('/transactions', const TransactionsScreen()),
        _route('/audit', const AuditCenterScreen()),
        _route('/insights', const AiInsightsScreen()),
        _route('/vendors', const VendorsScreen()),
        _route('/budget', const BudgetScreen()),
        _route('/reports', const ReportsScreen()),
        _route('/settings', const SettingsScreen()),
      ],
    ),
  ],
);

GoRoute _route(String path, Widget child) => GoRoute(
    path: path,
    pageBuilder: (context, state) => NoTransitionPage(child: child));

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 960;
          final compact = constraints.maxWidth < 600;
          return Scaffold(
            appBar: wide ? null : AppBar(title: const Text('FinSight AI')),
            drawer: wide ? null : const Drawer(child: AppSidebar()),
            body: Row(
              children: [
                if (wide) const SizedBox(width: 258, child: AppSidebar()),
                Expanded(
                  child: SafeArea(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        compact ? 14 : 22,
                        compact ? 14 : 22,
                        compact ? 14 : 22,
                        compact ? 22 : 28,
                      ),
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
}
