import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

import '../../../lista/presentation/screens/anadir_screen.dart';
import '../../../lista/presentation/screens/lista_screen.dart';
import 'despensa_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _indice = 0;

  void _irACompra() => setState(() => _indice = 0);

  @override
  Widget build(BuildContext context) {
    final pantallas = [
      const ListaScreen(),
      const DespensaScreen(),
      AnadirScreen(onAnadirManual: _irACompra),
    ];

    return Scaffold(
      body: IndexedStack(index: _indice, children: pantallas),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (index) => setState(() => _indice = index),
        backgroundColor: const AppColors.navigationBackground,
        indicatorColor: const AppColors.successIndicator,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Compra',
          ),
          NavigationDestination(
            icon: Icon(Icons.kitchen_outlined),
            selectedIcon: Icon(Icons.kitchen),
            label: 'Despensa',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Añadir',
          ),
        ],
      ),
    );
  }
}