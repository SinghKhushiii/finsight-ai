import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/app_state_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final email = TextEditingController(text: 'finance.demo@finsight.ai');
  final password = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 760;
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: narrow ? constraints.maxWidth : 0,
                        maxWidth: 1040,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(narrow ? 16 : 24),
                        child: narrow
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _brand(context, compact: true),
                                  const SizedBox(height: 14),
                                  _signInCard(context),
                                ],
                              )
                            : Row(
                                children: [
                                  Expanded(child: _brand(context)),
                                  SizedBox(
                                      width: 420, child: _signInCard(context)),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );

  Widget _brand(BuildContext context, {bool compact = false}) => Padding(
        padding: EdgeInsets.all(compact ? 8 : 26),
        child: Column(
          mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(LucideIcons.search, color: Colors.white),
            ),
            SizedBox(height: compact ? 14 : 22),
            Text(AppStrings.appName,
                style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 10),
            Text(AppStrings.tagline,
                style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      );

  Widget _signInCard(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Sign in', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 18),
              TextField(
                controller: email,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(LucideIcons.chrome),
                label: const Text('Continue with Google'),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: () {
                  ref.read(appStateProvider.notifier).demoLogin();
                  context.go('/upload');
                },
                icon: const Icon(LucideIcons.arrowRight),
                label: const Text('Continue as Demo'),
              ),
            ],
          ),
        ),
      );
}
