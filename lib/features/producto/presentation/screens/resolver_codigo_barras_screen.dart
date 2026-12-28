import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../despensa/presentation/providers/despensa_providers.dart';
import '../../../lista/presentation/providers/lista_providers.dart';
import '../../domain/entities/producto_off.dart';
import '../../domain/exceptions/producto_off_exception.dart';
import '../providers/producto_off_providers.dart';
import 'detalle_producto_off_screen.dart';
import 'producto_manual_escaneado_screen.dart';

class ResolverCodigoBarrasScreen extends ConsumerWidget {
  final String barcode;

  const ResolverCodigoBarrasScreen({super.key, required this.barcode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final local = ref.watch(productoLocalPorBarcodeProvider(barcode));

    return local.when(
      loading: () => const _CargandoCodigo(),
      error: (error, _) {
        developer.log('La búsqueda local ha fallado: $error', name: 'FollowTheDream.flow');
        return _ErrorCodigo(barcode: barcode, error: error);
      },
      data: (productoLocal) {
        developer.log(
          productoLocal == null
              ? 'Búsqueda local sin resultado; se inicia consulta OFF: $barcode'
              : 'Producto encontrado localmente: $barcode',
          name: 'FollowTheDream.flow',
        );
        if (productoLocal != null) {
          return _ProductoLocalScreen(producto: productoLocal);
        }

        final remoto = ref.watch(productoOffDetalleProvider(barcode));
        return remoto.when(
          loading: () => const _CargandoCodigo(),
          error: (error, _) {
            developer.log('OFF ha terminado con error: $error', name: 'FollowTheDream.flow');
            if (error is ProductoOffSinResultadosException ||
                error is ProductoOffSinDatosException) {
              return ProductoManualEscaneadoScreen(barcode: barcode);
            }
            return _ErrorCodigo(barcode: barcode, error: error);
          },
          data: (producto) {
            developer.log(
              producto == null ? 'OFF no devolvió producto' : 'OFF devolvió producto',
              name: 'FollowTheDream.flow',
            );
            if (producto == null) {
              return ProductoManualEscaneadoScreen(barcode: barcode);
            }
            return DetalleProductoOffScreen(barcode: barcode);
          },
        );
      },
    );
  }
}

class _ProductoLocalScreen extends ConsumerWidget {
  final ProductoOff producto;

  const _ProductoLocalScreen({required this.producto});

  Future<void> _anadirACompra(BuildContext context, WidgetRef ref) async {
    final anadido = await ref
        .read(listaPendienteProvider.notifier)
        .anadirDesdeEscaner(producto);
    if (!context.mounted) return;
    _mensaje(
      context,
      anadido ? 'Añadido a la lista de la compra' : 'Ya está en tu lista',
    );
  }

  Future<void> _anadirADespensa(BuildContext context, WidgetRef ref) async {
    await ref.read(despensaProvider.notifier).anadirDesdeEscaner(producto);
    if (!context.mounted) return;
    _mensaje(context, 'Añadido a la despensa');
  }

  void _mensaje(BuildContext context, String mensaje) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensaje),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryDark,
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Producto encontrado')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 64,
            color: AppColors.primary,
          ),
          const SizedBox(height: 20),
          Text(
            producto.nombre ?? 'Producto sin nombre',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Encontrado en los productos guardados en este dispositivo.',
            style: TextStyle(color: AppColors.muted, height: 1.5),
          ),
          const SizedBox(height: 12),
          Text(
            'Código de barras: ${producto.barcode}',
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: () => _anadirACompra(context, ref),
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Añadir a la lista'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _anadirADespensa(context, ref),
            icon: const Icon(Icons.kitchen_outlined),
            label: const Text('Añadir a la despensa'),
          ),
        ],
      ),
    );
  }
}

class _CargandoCodigo extends StatelessWidget {
  const _CargandoCodigo();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscando producto')),
      body: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorCodigo extends ConsumerWidget {
  final String barcode;
  final Object error;

  const _ErrorCodigo({required this.barcode, required this.error});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mensaje = error is ProductoOffSinConexionException ||
            error is ProductoOffTimeoutException
        ? (error as ProductoOffException).mensaje
        : 'No se ha podido consultar el producto. Inténtalo de nuevo o introduce los datos manualmente.';
    return Scaffold(
      appBar: AppBar(title: const Text('No se pudo consultar')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_outlined, size: 48, color: AppColors.muted),
            const SizedBox(height: 16),
            Text(mensaje, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => ref.invalidate(productoOffDetalleProvider(barcode)),
              child: const Text('Reintentar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => ProductoManualEscaneadoScreen(barcode: barcode),
                ),
              ),
              child: const Text('Introducir datos manualmente'),
            ),
          ],
        ),
      ),
    );
  }
}
