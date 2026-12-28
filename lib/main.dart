import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/provider_retry.dart';
import 'core/theme/app_theme.dart';
import 'features/despensa/presentation/screens/app_shell.dart';

void main() => runApp(
      ProviderScope(
        retry: noAutomaticProviderRetry,
        child: const App(),
      ),
    );

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FollowTheDream',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AppShell(),
    );
  }
}
