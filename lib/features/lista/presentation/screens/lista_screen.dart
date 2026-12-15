import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/widgets/origen_producto_etiqueta.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/lista_providers.dart';

class ListaScreen extends ConsumerStatefulWidget {
  const ListaScreen({super.key});

  @override
  ConsumerState<ListaScreen> createState() => _ListaScreenState();
}

class _ListaScreenState extends ConsumerState<ListaScreen> {
  final _controller = TextEditingController();
  final Set<String> _completando = {};
  final Set<String> _eliminando = {};

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _mostrarMensaje(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: AppColors.success),
              const SizedBox(width: 10),
              Expanded(child: Text(mensaje)),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          duration: const Duration(milliseconds: 2200),
        ),
      );
  }

  Future<void> _anadir() async {
    final nombre = _controller.text.trim();
    if (nombre.isEmpty) return;
    final anadido = await ref.read(listaPendienteProvider.notifier).anadir(nombre);
    if (!mounted) return;
    _controller.clear();
    if (!anadido) _mostrarMensaje('Ya está en tu lista');
  }

  Future<void> _marcarComprado(String id, String nombre) async {
    if (_completando.contains(id) || _eliminando.contains(id)) return;
    setState(() => _completando.add(id));
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (!mounted) return;
    await ref.read(listaPendienteProvider.notifier).marcarComprado(id);
    if (!mounted) return;
    setState(() => _completando.remove(id));
    _mostrarMensaje('$nombre pasa a la despensa');
  }

  Future<void> _eliminar(String id) async {
    if (_completando.contains(id) || _eliminando.contains(id)) return;
    setState(() => _eliminando.add(id));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    await ref.read(listaPendienteProvider.notifier).eliminar(id);
    if (!mounted) return;
    setState(() => _eliminando.remove(id));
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
            Text(
              'Lista de la compra',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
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
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _anadir,
                  icon: const Icon(Icons.add),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(54, 54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            pendientes.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('No se pudo cargar la lista: $e'),
              data: (items) => Row(
                children: [
                  Text(
                    'Pendientes',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                  ),
                  const Spacer(),
                  if (items.isNotEmpty)
                    Text(
                      '${items.length}',
                      style: const TextStyle(
                        color: AppColors.mutedStrong,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: pendientes.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (items) => items.isEmpty
                    ? const _EstadoVacioCompra()
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 8),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final completando = _completando.contains(item.id);
                          final eliminando = _eliminando.contains(item.id);
                          return AnimatedSize(
                            key: ValueKey(item.id),
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.ease,
                            alignment: Alignment.topCenter,
                            child: eliminando
                                ? const SizedBox(width: double.infinity, height: 0)
                                : AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    constraints: const BoxConstraints(minHeight: 66),
                                    padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                                    decoration: BoxDecoration(
                                      color: completando
                                          ? AppColors.successBackground
                                          : AppColors.surface,
                                      border: Border.all(
                                        color: completando
                                            ? AppColors.borderSelected
                                            : AppColors.border,
                                      ),
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: Row(
                                      children: [
                                        Semantics(
                                          button: true,
                                          label: 'Marcar ${item.nombre} como comprado',
                                          child: Material(
                                            color: Colors.transparent,
                                            shape: const CircleBorder(),
                                            child: InkWell(
                                              customBorder: const CircleBorder(),
                                              onTap: () => _marcarComprado(item.id, item.nombre),
                                              child: AnimatedContainer(
                                                duration: const Duration(milliseconds: 200),
                                                width: 28,
                                                height: 28,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: completando
                                                        ? AppColors.primary
                                                        : AppColors.checkboxBorder,
                                                    width: 1.5,
                                                  ),
                                                  color: completando
                                                      ? AppColors.primary
                                                      : AppColors.surface,
                                                ),
                                                child: Icon(
                                                  Icons.check,
                                                  size: 16,
                                                  color: completando
                                                      ? Colors.white
                                                      : Colors.transparent,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              AnimatedDefaultTextStyle(
                                                duration: const Duration(milliseconds: 200),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 15,
                                                  color: completando
                                                      ? AppColors.textSecondary
                                                      : AppColors.primaryDark,
                                                  decoration: completando
                                                      ? TextDecoration.lineThrough
                                                      : TextDecoration.none,
                                                  decorationThickness: 1.5,
                                                ),
                                                child: Text(item.nombre),
                                              ),
                                              const SizedBox(height: 5),
                                              OrigenProductoEtiqueta(origen: item.origen),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Eliminar de pendientes',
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

class _EstadoVacioCompra extends StatelessWidget {
  const _EstadoVacioCompra();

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
                Icons.shopping_cart_outlined,
                color: AppColors.primary,
                size: 25,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Todo comprado',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Escribe un producto arriba cuando algo se acabe en casa.',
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
