import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/despensa_providers.dart';

class DespensaScreen extends ConsumerStatefulWidget {
  const DespensaScreen({super.key});

  @override
  ConsumerState<DespensaScreen> createState() => _DespensaScreenState();
}

class _DespensaScreenState extends ConsumerState<DespensaScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _anadir() {
    final nombre = _controller.text.trim();
    if (nombre.isEmpty) return;
    ref.read(despensaProvider.notifier).anadir(nombre);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final despensa = ref.watch(despensaProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mi despensa')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Añadir producto',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _anadir(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _anadir, child: const Icon(Icons.add)),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: despensa.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (items) => items.isEmpty
                    ? const Center(child: Text('Tu despensa está vacía'))
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final item = items[i];
                          return ListTile(
                            title: Text(item.producto.nombre),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => ref
                                  .read(despensaProvider.notifier)
                                  .eliminar(item.id),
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