import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../despensa/presentation/providers/despensa_providers.dart';
import '../../../lista/presentation/providers/lista_providers.dart';
import '../../domain/entities/producto_off.dart';

class ProductoManualEscaneadoScreen extends ConsumerStatefulWidget {
  final String barcode;

  const ProductoManualEscaneadoScreen({super.key, required this.barcode});

  @override
  ConsumerState<ProductoManualEscaneadoScreen> createState() =>
      _ProductoManualEscaneadoScreenState();
}

class _ProductoManualEscaneadoScreenState
    extends ConsumerState<ProductoManualEscaneadoScreen> {
  final _nombreController = TextEditingController();
  bool _guardando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _anadir({required bool aCompra}) async {
    final nombre = _nombreController.text.trim();
    if (nombre.isEmpty || _guardando) return;
    setState(() => _guardando = true);
    try {
      final producto = ProductoOff(barcode: widget.barcode, nombre: nombre);
      if (aCompra) {
        await ref.read(listaPendienteProvider.notifier).anadirDesdeEscaner(producto);
      } else {
        await ref.read(despensaProvider.notifier).anadirDesdeEscaner(producto);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              aCompra ? 'Añadido a la lista de la compra' : 'Añadido a la despensa',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.primaryDark,
          ),
        );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Producto no encontrado')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(
            Icons.qr_code_scanner,
            size: 56,
            color: AppColors.primary,
          ),
          const SizedBox(height: 18),
          Text(
            'No está en Open Food Facts',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Puedes crear tu propia ficha. Guardaremos el código para reconocerlo la próxima vez.',
            style: TextStyle(color: AppColors.muted, height: 1.5),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: _nombreController,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'Nombre del producto',
              hintText: 'Ej. Leche entera',
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.beige,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Código de barras: ${widget.barcode}',
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _guardando ? null : () => _anadir(aCompra: true),
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Añadir a la lista'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _guardando ? null : () => _anadir(aCompra: false),
            icon: const Icon(Icons.kitchen_outlined),
            label: const Text('Añadir a la despensa'),
          ),
        ],
      ),
    );
  }
}
