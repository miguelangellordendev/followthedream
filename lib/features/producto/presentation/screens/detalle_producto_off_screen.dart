import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../despensa/presentation/providers/despensa_providers.dart';
import '../../../lista/presentation/providers/lista_providers.dart';
import '../../domain/entities/producto_off.dart';
import '../../domain/exceptions/producto_off_exception.dart';
import '../providers/producto_off_providers.dart';
import '../widgets/atribucion_off.dart';

class DetalleProductoOffScreen extends ConsumerWidget {
  final String barcode;

  const DetalleProductoOffScreen({super.key, required this.barcode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final producto = ref.watch(productoOffDetalleProvider(barcode));

    return Scaffold(
      appBar: AppBar(title: const Text('Producto')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: producto.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _EstadoDetalleError(error: error),
                data: (item) => item == null
                    ? const _EstadoDetalleError(
                        error: ProductoOffSinResultadosException(),
                      )
                    : _ContenidoDetalle(producto: item),
              ),
            ),
            const AtribucionOff(),
          ],
        ),
      ),
    );
  }
}

class _ContenidoDetalle extends ConsumerWidget {
  final ProductoOff producto;

  const _ContenidoDetalle({required this.producto});

  void _mostrarMensaje(BuildContext context, String mensaje) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensaje),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        ),
      );
  }

  Future<void> _anadirALista(BuildContext context, WidgetRef ref) async {
    final anadido = await ref
        .read(listaPendienteProvider.notifier)
        .anadirDesdeOff(producto);
    if (!context.mounted) return;
    _mostrarMensaje(
      context,
      anadido ? 'Añadido a la lista de la compra' : 'Ya está en tu lista',
    );
  }

  Future<void> _anadirADespensa(BuildContext context, WidgetRef ref) async {
    await ref.read(despensaProvider.notifier).anadirDesdeOff(producto);
    if (!context.mounted) return;
    _mostrarMensaje(context, 'Añadido a la despensa');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datos = <(String, String)>[
      if (producto.marca != null) ('Marca', producto.marca!),
      if (producto.cantidad != null) ('Cantidad', producto.cantidad!),
      if (producto.nutriscore != null)
        ('Nutri-Score', producto.nutriscore!.toUpperCase()),
      if (producto.kcalPor100g != null)
        ('Energía', '\${producto.kcalPor100g!.toStringAsFixed(0)} kcal / 100 g'),
      if (producto.alergenos != null) ('Alérgenos', producto.alergenos!),
      if (producto.ingredientes != null)
        ('Ingredientes', producto.ingredientes!),
      ('Código de barras', producto.barcode),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        Center(
          child: Container(
            width: 190,
            height: 190,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(24),
            ),
            child: producto.imagen == null
                ? const Icon(
                    Icons.fastfood_outlined,
                    size: 64,
                    color: AppColors.muted,
                  )
                : Image.network(
                    producto.imagen!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.fastfood_outlined,
                      size: 64,
                      color: AppColors.muted,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          producto.nombre ?? 'Producto sin nombre',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 16),
        ...datos.map(
          (dato) => _FilaDato(titulo: dato.$1, valor: dato.$2),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => _anadirALista(context, ref),
          icon: const Icon(Icons.add_shopping_cart),
          label: const Text('Añadir a la lista'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _anadirADespensa(context, ref),
          icon: const Icon(Icons.kitchen_outlined),
          label: const Text('Añadir a la despensa'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primaryDark,
            side: const BorderSide(color: AppColors.border),
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _FilaDato extends StatelessWidget {
  final String titulo;
  final String valor;

  const _FilaDato({required this.titulo, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            valor,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _EstadoDetalleError extends StatelessWidget {
  final Object error;

  const _EstadoDetalleError({required this.error});

  @override
  Widget build(BuildContext context) {
    final mensaje = error is ProductoOffException
        ? (error as ProductoOffException).mensaje
        : 'No se ha podido cargar la información del producto.';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.info_outline,
              color: AppColors.muted,
              size: 44,
            ),
            const SizedBox(height: 14),
            const Text(
              'Información no disponible',
              style: TextStyle(
                color: AppColors.primaryDark,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}
