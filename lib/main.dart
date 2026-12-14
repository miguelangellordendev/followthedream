import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/despensa/presentation/screens/app_shell.dart';

void main() => runApp(const ProviderScope(child: App()));

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    const verde = Color(0xFF315B3B);
    return MaterialApp(
      title: 'FollowTheDream',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: verde),
        scaffoldBackgroundColor: const Color(0xFFF5F1E8),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF5F1E8)),
        navigationBarTheme: const NavigationBarThemeData(
          labelTextStyle: WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
        ),
      ),
      home: const AppShell(),
    );
  }
}