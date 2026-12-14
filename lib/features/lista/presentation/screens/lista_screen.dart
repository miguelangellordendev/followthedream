import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/lista_providers.dart';

class ListaScreen extends ConsumerStatefulWidget {
  const ListaScreen({super.key});

  @override
  ConsumerState<ListaScreen> createState() => _ListaScreenState();
}

class _ListaScreenState extends ConsumerState<ListaScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _anadir() async {
    final nombre = _controller.text.trim();
    if (nombre.isEmpty) return;
    await ref.read(listaPendienteProvider.notifier).anadir(nombre);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final pendientes = ref.watch(listaPendienteProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lista de la compra', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _anadir(),
                    decoration: InputDecoration(
                      hintText: '¿Qué necesitas?',
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.72),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: _anadir,
                  icon: const Icon(Icons.add),
                  style: IconButton.styleFrom(backgroundColor: const Color(0xFF315B3B), foregroundColor: Colors.white, minimumSize: const Size(54, 54)),
                ),
              ],
            ),
            const SizedBox(height: 28),
            pendientes.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('No se pudo cargar la lista: $e'),
              data: (items) => Row(
                children: [
                  Text('Pendientes', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(width: 8),
                  Text('${items.length}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: const Color(0xFF66806A))),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: pendientes.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (items) => items.isEmpty
                    ? const Center(child: Text('Todo comprado', style: TextStyle(color: Color(0xFF718071))))
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, indent: 42),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Checkbox(
                              value: false,
                              activeColor: const Color(0xFF315B3B),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                              onChanged: (_) => ref.read(listaPendienteProvider.notifier).marcarComprado(item.id),
                            ),
                            title: Text(item.nombre, style: const TextStyle(fontWeight: FontWeight.w500)),
                            trailing: IconButton(
                              tooltip: 'Eliminar de pendientes',
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: () => ref.read(listaPendienteProvider.notifier).eliminar(item.id),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}