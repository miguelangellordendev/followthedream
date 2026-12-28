import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../despensa/presentation/providers/despensa_providers.dart';
import '../../../lista/presentation/providers/lista_providers.dart';
import '../../data/ticket_ocr_service.dart';
import '../../domain/ticket_ocr_parser.dart';

class EscanearTicketScreen extends ConsumerStatefulWidget {
  const EscanearTicketScreen({super.key});

  @override
  ConsumerState<EscanearTicketScreen> createState() => _EscanearTicketScreenState();
}

class _EscanearTicketScreenState extends ConsumerState<EscanearTicketScreen> {
  final _ocr = TicketOcrService();
  final _parser = TicketOcrParser();
  final _controllers = <TextEditingController>[];
  final _seleccionados = <bool>[];
  bool _cargando = false;
  String? _error;
  String _destino = 'compra';

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    _ocr.cerrar();
    super.dispose();
  }

  Future<void> _leer() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final texto = await _ocr.leerTicket();
      if (!mounted) return;
      if (texto == null) {
        setState(() => _cargando = false);
        return;
      }
      final nombres = _parser.parse(texto);
      for (final controller in _controllers) {
        controller.dispose();
      }
      setState(() {
        _controllers
          ..clear()
          ..addAll(
            nombres.map((nombre) => TextEditingController(text: nombre)),
          );
        _seleccionados
          ..clear()
          ..addAll(List<bool>.filled(nombres.length, true));
        _cargando = false;
        if (nombres.isEmpty) {
          _error =
              'No se han detectado productos. Prueba con otra foto más nítida.';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error =
            'No se ha podido leer el ticket. Comprueba los permisos e inténtalo de nuevo.';
      });
    }
  }

  Future<void> _anadir() async {
    final nombres = [
      for (var i = 0; i < _controllers.length; i++)
        if (_seleccionados[i] && _controllers[i].text.trim().isNotEmpty)
          _controllers[i].text.trim(),
    ];
    if (nombres.isEmpty) return;
    setState(() => _cargando = true);
    try {
      if (_destino == 'compra') {
        for (final nombre in nombres) {
          await ref
              .read(listaPendienteProvider.notifier)
              .anadirDesdeTicket(nombre);
        }
      } else {
        for (final nombre in nombres) {
          await ref.read(despensaProvider.notifier).anadirDesdeTicket(nombre);
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${nombres.length} productos añadidos.')),
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error =
            'No se han podido añadir todos los productos. Inténtalo de nuevo.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hayProductos = _controllers.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear ticket')),
      body: SafeArea(
        child: _cargando
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (!hayProductos) ...[
                    const Icon(
                      Icons.receipt_long_outlined,
                      size: 64,
                      color: AppColors.muted,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Fotografía tu ticket',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Leeremos el texto del ticket en el dispositivo. Después podrás revisar y corregir los productos detectados.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _leer,
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Hacer foto del ticket'),
                    ),
                  ] else ...[
                    Text(
                      'Revisa los productos',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Desmarca las líneas que no sean productos y corrige los nombres si hace falta.',
                    ),
                    const SizedBox(height: 16),
                    for (var i = 0; i < _controllers.length; i++)
                      Row(
                        children: [
                          Checkbox(
                            value: _seleccionados[i],
                            onChanged: (v) =>
                                setState(() => _seleccionados[i] = v ?? false),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _controllers[i],
                              decoration: const InputDecoration(isDense: true),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      initialValue: _destino,
                      decoration: const InputDecoration(
                        labelText: 'Añadir los productos a',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'compra',
                          child: Text('Lista de la compra'),
                        ),
                        DropdownMenuItem(
                          value: 'despensa',
                          child: Text('Despensa'),
                        ),
                      ],
                      onChanged: (v) =>
                          setState(() => _destino = v ?? 'compra'),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _leer,
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Volver a fotografiar'),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: _anadir,
                      icon: const Icon(Icons.add),
                      label: const Text('Añadir productos seleccionados'),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                ],
              ),
      ),
    );
  }
}
