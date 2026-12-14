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
            Text(
              'Despensa',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 6),
            despensa.when(
              loading: () => const SizedBox(height: 20),
              error: (e, _) => const SizedBox(height: 20),
              data: (items) => Text(
                items.isEmpty
                    ? 'Sin productos en casa'
                    : '${items.length} ${items.length == 1 ? 'producto' : 'productos'} en casa',
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF7A8179),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  'En casa',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF66766B),
                      ),
                ),
                const Spacer(),
                despensa.when(
                  loading: () => const SizedBox.shrink(),
                  error: (e, _) => const SizedBox.shrink(),
                  data: (items) => items.isEmpty
                      ? const SizedBox.shrink()
                      : Text(
                          '${items.length}',
                          style: const TextStyle(
                            color: Color(0xFF66806A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: despensa.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) =>
                    Center(child: Text('No se pudo cargar la despensa: $e')),
                data: (items) => items.isEmpty
                    ? const Center(
                        child: Text(
                          'La despensa está vacía',
                          style: TextStyle(color: Color(0xFF718071)),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 8),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final nombre = item.producto.nombre;
                          return Container(
                            constraints: const BoxConstraints(minHeight: 66),
                            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFEFB),
                              border: Border.all(
                                color: const Color(0xFFE7E5DC),
                              ),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8EFE7),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    nombre.isEmpty
                                        ? '?'
                                        : nombre[0].toUpperCase(),
                                    style: const TextStyle(
                                      color: Color(0xFF315B3B),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        nombre,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        _etiquetaCompra(item.compradoEn),
                                        style: const TextStyle(
                                          color: Color(0xFF7A8179),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Quitar de la despensa',
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 20,
                                    color: Color(0xFF78847B),
                                  ),
                                  onPressed: () => ref
                                      .read(despensaProvider.notifier)
                                      .eliminar(item.id),
                                ),
                              ],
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