import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/widgets/origen_producto_etiqueta.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/despensa_providers.dart';

class DespensaScreen extends ConsumerStatefulWidget {
  const DespensaScreen({super.key});

  @override
  ConsumerState<DespensaScreen> createState() => _DespensaScreenState();
}

class _DespensaScreenState extends ConsumerState<DespensaScreen> {
  final Set<String> _eliminando = {};

  String _etiquetaCompra(DateTime? fecha) {
    if (fecha == null) return 'Fecha no disponible';
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final dia = DateTime(fecha.year, fecha.month, fecha.day);
    final diferencia = hoy.difference(dia).inDays;
    if (diferencia == 0) return 'Comprado hoy';
    if (diferencia == 1) return 'Comprado ayer';
    const meses = [
      'ene', 'feb', 'mar', 'abr', 'may', 'jun',
      'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
    ];
    final fechaBreve = '${fecha.day} ${meses[fecha.month - 1]}';
    return fecha.year == ahora.year
        ? 'Comprado el $fechaBreve'
        : 'Comprado el $fechaBreve ${fecha.year}';
  }

  Future<void> _eliminar(String id) async {
    if (_eliminando.contains(id)) return;
    setState(() => _eliminando.add(id));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    await ref.read(despensaProvider.notifier).eliminar(id);
    if (!mounted) return;
    setState(() => _eliminando.remove(id));
  }

  @override
  Widget build(BuildContext context) {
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
            const SizedBox(height: 28),
            Row(
              children: [
                Text(
                  'En casa',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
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
                            color: AppColors.mutedStrong,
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
                    ? const _EstadoVacioDespensa()
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 8),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final nombre = item.producto.nombre;
                          final eliminando = _eliminando.contains(item.id);
                          return AnimatedSize(
                            key: ValueKey(item.id),
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.ease,
                            alignment: Alignment.topCenter,
                            child: eliminando
                                ? const SizedBox(width: double.infinity, height: 0)
                                : Container(
                                    constraints: const BoxConstraints(minHeight: 66),
                                    padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 44,
                                          height: 44,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: AppColors.successBackground,
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: Text(
                                            nombre.isEmpty
                                                ? '?'
                                                : nombre[0].toUpperCase(),
                                            style: const TextStyle(
                                              color: AppColors.successText,
                                              fontSize: 19,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                                  color: AppColors.textSecondary,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              OrigenProductoEtiqueta(origen: item.origen),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Quitar de la despensa',
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 20,
                                            color: AppColors.mutedLight,
                                          ),
                                          onPressed: () => _eliminar(item.id),
                                        ),
                                      ],
                                    ),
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

class _EstadoVacioDespensa extends StatelessWidget {
  const _EstadoVacioDespensa();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 36, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.beige,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                color: AppColors.primary,
                size: 25,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'La despensa está vacía',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Cuando marques un producto como comprado en la lista, aparecerá aquí.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
