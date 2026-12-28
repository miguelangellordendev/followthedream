import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../producto/presentation/screens/buscar_producto_off_screen.dart';
import '../../../producto/presentation/screens/escanear_producto_screen.dart';
import '../../../ticket/presentation/screens/escanear_ticket_screen.dart';

class AnadirScreen extends StatelessWidget {
  final VoidCallback onAnadirManual;

  const AnadirScreen({super.key, required this.onAnadirManual});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Añadir',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 28),
            _OpcionDestacada(onTap: onAnadirManual),
            const SizedBox(height: 10),
            _OpcionAnadir(
              icon: Icons.search,
              titulo: 'Buscar en Open Food Facts',
              descripcion: 'Busca productos y consulta su información nutricional e ingredientes.',
              proximamente: false,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const BuscarProductoOffScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            _OpcionAnadir(
              icon: Icons.qr_code_scanner,
              titulo: 'Escanear código de barras',
              descripcion: 'Busca primero en tus productos y después en Open Food Facts.',
              proximamente: false,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const EscanearProductoScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            const _OpcionAnadir(
              icon: Icons.camera_alt_outlined,
              titulo: 'Fotografiar producto',
              descripcion: 'Haz una foto del producto que tienes delante.',
            ),
            const SizedBox(height: 10),
            _OpcionAnadir(
              icon: Icons.receipt_long_outlined,
              titulo: 'Escanear ticket de compra',
              descripcion: 'Lee el ticket y añade los productos detectados de una vez.',
              proximamente: false,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EscanearTicketScreen(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpcionDestacada extends StatelessWidget {
  final VoidCallback onTap;

  const _OpcionDestacada({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.onPrimary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      color: AppColors.onPrimary,
                      size: 25,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.onPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Añadir manualmente',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Escribe el nombre del producto y apárcalo en tu lista de la compra.',
                style: TextStyle(
                  color: AppColors.successSoft,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OpcionAnadir extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final String descripcion;
  final VoidCallback? onTap;
  final bool proximamente;

  const _OpcionAnadir({
    required this.icon,
    required this.titulo,
    required this.descripcion,
    this.onTap,
    this.proximamente = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.beige,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: AppColors.muted, size: 23),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      descripcion,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (proximamente) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.beige,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Próximamente',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
