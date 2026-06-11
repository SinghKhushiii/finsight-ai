import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_state_provider.dart';
import 'router.dart';
import 'theme.dart';

class FinSightApp extends ConsumerWidget {
  const FinSightApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'FinSight AI',
        theme: FinSightTheme.light(),
        darkTheme: FinSightTheme.dark(),
        themeMode: ref.watch(appStateProvider).themeMode,
        routerConfig: finSightRouter,
      );
}
