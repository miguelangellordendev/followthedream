import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class AtribucionOff extends StatelessWidget {
  const AtribucionOff({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: const Text(
        'Datos de Open Food Facts · ODbL 1.0.0 · Imágenes CC BY-SA 3.0',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.muted, fontSize: 11),
      ),
    );
  }
}
