import 'package:flutter/material.dart';

class AnadirScreen extends StatelessWidget {
  final VoidCallback onAnadirManual;

  const AnadirScreen({super.key, required this.onAnadirManual});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Añadir', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 28),
            _OpcionAnadir(
              icon: Icons.edit_outlined,
              titulo: 'Añadir manualmente',
              descripcion: 'Escribe lo que necesitas comprar',
              onTap: onAnadirManual,
            ),
            const SizedBox(height: 12),
            const _OpcionAnadir(
              icon: Icons.qr_code_scanner,
              titulo: 'Escanear código de barras',
              descripcion: 'Próximamente',
              proximo: true,
            ),
            const SizedBox(height: 12),
            const _OpcionAnadir(
              icon: Icons.camera_alt_outlined,
              titulo: 'Fotografiar producto',
              descripcion: 'Próximamente',
              proximo: true,
            ),
            const SizedBox(height: 12),
            const _OpcionAnadir(
              icon: Icons.receipt_long_outlined,
              titulo: 'Escanear ticket',
              descripcion: 'Próximamente',
              proximo: true,
            ),
          ],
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
  final bool proximo;

  const _OpcionAnadir({
    required this.icon,
    required this.titulo,
    required this.descripcion,
    this.onTap,
    this.proximo = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = proximo ? const Color(0xFF9A9D91) : const Color(0xFF315B3B);
    return ListTile(
      onTap: onTap,
      enabled: !proximo,
      tileColor: Colors.white.withValues(alpha: 0.65),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      leading: Icon(icon, color: color),
      title: Text(titulo, style: TextStyle(fontWeight: FontWeight.w600, color: proximo ? color : null)),
      subtitle: Text(descripcion),
      trailing: proximo ? null : const Icon(Icons.arrow_forward_ios, size: 16),
    );
  }
}