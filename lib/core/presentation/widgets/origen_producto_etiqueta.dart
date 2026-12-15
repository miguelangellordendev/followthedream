import 'package:flutter/material.dart';

import '../../domain/origen_producto.dart';
import '../../theme/app_colors.dart';

class OrigenProductoEtiqueta extends StatelessWidget {
  final OrigenProducto origen;

  const OrigenProductoEtiqueta({super.key, required this.origen});

  @override
  Widget build(BuildContext context) {
    final (icono, fondo, texto) = switch (origen) {
      OrigenProducto.manual => (
          Icons.edit_outlined,
          AppColors.beige,
          AppColors.muted,
        ),
      OrigenProducto.openFoodFacts => (
          Icons.public_outlined,
          AppColors.successBackground,
          AppColors.successText,
        ),
      OrigenProducto.escaneado => (
          Icons.qr_code_scanner,
          AppColors.beige,
          AppColors.muted,
        ),
      OrigenProducto.ticket => (
          Icons.receipt_long_outlined,
          AppColors.beige,
          AppColors.muted,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 11, color: texto),
          const SizedBox(width: 4),
          Text(
            origen.etiqueta,
            style: TextStyle(
              color: texto,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}
