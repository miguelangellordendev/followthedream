import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/despensa_providers.dart';

class DespensaScreen extends ConsumerWidget {
  const DespensaScreen({super.key});

  String _etiquetaCompra(DateTime? fecha) {
    if (fecha == null) return 'Fecha no disponible';
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final dia = DateTime(fecha.year, fecha.month, fecha.day);
    final diferencia = hoy.difference(dia).inDays;
    if (diferencia == 0) return 'Comprado hoy';
    if (diferencia == 1) return 'Comprado ayer';
    return 'Comprado el ${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final despensa = ref.watch(despensaProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Despensa', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 24),
            Expanded(
              child: despensa.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('No se pudo cargar la despensa: $e')),
                data: (items) => items.isEmpty
                    ? const Center(child: Text('Todavía no tienes productos en casa.'))
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final item = items[i];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(item.producto.nombre, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text(_etiquetaCompra(item.compradoEn)),
                            trailing: IconButton(
                              tooltip: 'Eliminar de la despensa',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => ref.read(despensaProvider.notifier).eliminar(item.id),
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