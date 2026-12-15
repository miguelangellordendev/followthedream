import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/constants/producto_off_constants.dart';
import 'resolver_codigo_barras_screen.dart';

class EscanearProductoScreen extends StatefulWidget {
  const EscanearProductoScreen({super.key});

  @override
  State<EscanearProductoScreen> createState() => _EscanearProductoScreenState();
}

class _EscanearProductoScreenState extends State<EscanearProductoScreen> {
  bool _procesando = false;

  void _alDetectar(BarcodeCapture captura) {
    if (_procesando) return;
    for (final codigo in captura.barcodes) {
      final valor = codigo.rawValue?.trim();
      if (valor == null || !productoOffCodigoBarrasPattern.hasMatch(valor)) {
        continue;
      }
      _procesando = true;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ResolverCodigoBarrasScreen(barcode: valor),
        ),
      );
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear producto')),
      body: Stack(
        children: [
          MobileScanner(
            controller: MobileScannerController(
              detectionSpeed: DetectionSpeed.noDuplicates,
              formats: const [
                BarcodeFormat.ean13,
                BarcodeFormat.ean8,
                BarcodeFormat.upcA,
                BarcodeFormat.upcE,
              ],
            ),
            onDetect: _alDetectar,
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 36,
            child: Column(
              children: [
                Container(
                  width: 270,
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Coloca el código de barras dentro del recuadro',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
