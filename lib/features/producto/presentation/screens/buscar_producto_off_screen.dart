import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/producto_off.dart';
import '../../domain/exceptions/producto_off_exception.dart';
import '../providers/producto_off_providers.dart';
import 'detalle_producto_off_screen.dart';

class BuscarProductoOffScreen extends ConsumerStatefulWidget {
  const BuscarProductoOffScreen({super.key});

  @override
  ConsumerState<BuscarProductoOffScreen> createState() =>
      _BuscarProductoOffScreenState();
}

class _BuscarProductoOffScreenState
    extends ConsumerState<BuscarProductoOffScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _consulta = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _alCambiarTexto(String texto) {
    _debounce?.cancel();
    final consulta = texto.trim();
    final esCodigo = RegExp(r'^\d{8,14}$').hasMatch(consulta);
    if (consulta.length < 3 && !esCodigo) {
      setState(() => _consulta = '');
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 850), () {
      if (mounted) setState(() => _consulta = consulta);
    });
  }

  void _abrirDetalle(ProductoOff producto) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetalleProductoOffScreen(barcode: producto.barcode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resultado = _consulta.isEmpty
        ? null
        : ref.watch(productoOffBusquedaProvider(_consulta));

    return Scaffold(
      appBar: AppBar(title: const Text('Buscar producto')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: TextField(
                controller: _controller,
                autofocus: true,
                onChanged: _alCambiarTexto,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Nombre o código de barras',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: 'Limpiar búsqueda',
                    onPressed: () {
                      _controller.clear();
                      _debounce?.cancel();
                      setState(() => _consulta = '');
                    },
                    icon: const Icon(Icons.close),
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
            ),
            Expanded(
              child: resultado == null
                  ? const _EstadoBusquedaInicial()
                  : resultado.when(
                      loading: () => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      error: (error, _) => _EstadoError(error: error),
                      data: (productos) => productos.isEmpty
                          ? const _EstadoSinResultados()
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                              itemCount: productos.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final producto = productos[index];
                                return _ResultadoProducto(
                                  producto: producto,
                                  onTap: () => _abrirDetalle(producto),
                                );
                              },
                            ),
                    ),
            ),
            const _AtribucionOff(),
          ],
        ),
      ),
    );
  }
}

class _ResultadoProducto extends StatelessWidget {
  final ProductoOff producto;
  final VoidCallback onTap;

  const _ResultadoProducto({
    required this.producto,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              _ImagenProducto(url: producto.imagen, size: 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      producto.nombre ?? 'Producto sin nombre',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    if (producto.marca != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        producto.marca!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagenProducto extends StatelessWidget {
  final String? url;
  final double size;

  const _ImagenProducto({required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.beige,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: url == null
          ? const Icon(Icons.fastfood_outlined, color: AppColors.muted, size: 28)
          : Image.network(
              url!,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.fastfood_outlined,
                color: AppColors.muted,
                size: 28,
              ),
            ),
    );
  }
}

class _EstadoBusquedaInicial extends StatelessWidget {
  const _EstadoBusquedaInicial();

  @override
  Widget build(BuildContext context) {
    return const _MensajeEstado(
      icon: Icons.search,
      titulo: 'Encuentra un producto',
      mensaje: 'Escribe al menos 3 caracteres o introduce un código de barras.',
    );
  }
}

class _EstadoSinResultados extends StatelessWidget {
  const _EstadoSinResultados();

  @override
  Widget build(BuildContext context) {
    return const _MensajeEstado(
      icon: Icons.inventory_2_outlined,
      titulo: 'No hay resultados',
      mensaje: 'Prueba con otro nombre o comprueba el código de barras.',
    );
  }
}

class _EstadoError extends StatelessWidget {
  final Object error;

  const _EstadoError({required this.error});

  @override
  Widget build(BuildContext context) {
    final mensaje = error is ProductoOffException
        ? (error as ProductoOffException).mensaje
        : 'No se ha podido consultar Open Food Facts. Inténtalo de nuevo.';
    return _MensajeEstado(
      icon: Icons.cloud_off_outlined,
      titulo: 'No se pudo completar la búsqueda',
      mensaje: mensaje,
    );
  }
}

class _MensajeEstado extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final String mensaje;

  const _MensajeEstado({
    required this.icon,
    required this.titulo,
    required this.mensaje,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: AppColors.muted),
            const SizedBox(height: 14),
            Text(
              titulo,
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.muted,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AtribucionOff extends StatelessWidget {
  const _AtribucionOff();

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
).hasMatch(consulta);
    if (consulta.length < 3 && !esCodigo) {
      setState(() => _consulta = '');
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 850), () {
      if (mounted) setState(() => _consulta = consulta);
    });
  }

  void _abrirDetalle(ProductoOff producto) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetalleProductoOffScreen(barcode: producto.barcode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resultado = _consulta.isEmpty
        ? null
        : ref.watch(productoOffBusquedaProvider(_consulta));

    return Scaffold(
      appBar: AppBar(title: const Text('Buscar producto')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: TextField(
                controller: _controller,
                autofocus: true,
                onChanged: _alCambiarTexto,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Nombre o código de barras',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: 'Limpiar búsqueda',
                    onPressed: () {
                      _controller.clear();
                      _debounce?.cancel();
                      setState(() => _consulta = '');
                    },
                    icon: const Icon(Icons.close),
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
            ),
            Expanded(
              child: resultado == null
                  ? const _EstadoBusquedaInicial()
                  : resultado.when(
                      loading: () => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      error: (error, _) => _EstadoError(error: error),
                      data: (productos) => productos.isEmpty
                          ? const _EstadoSinResultados()
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                              itemCount: productos.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final producto = productos[index];
                                return _ResultadoProducto(
                                  producto: producto,
                                  onTap: () => _abrirDetalle(producto),
                                );
                              },
                            ),
                    ),
            ),
            const _AtribucionOff(),
          ],
        ),
      ),
    );
  }
}

class _ResultadoProducto extends StatelessWidget {
  final ProductoOff producto;
  final VoidCallback onTap;

  const _ResultadoProducto({
    required this.producto,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              _ImagenProducto(url: producto.imagen, size: 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      producto.nombre ?? 'Producto sin nombre',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    if (producto.marca != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        producto.marca!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagenProducto extends StatelessWidget {
  final String? url;
  final double size;

  const _ImagenProducto({required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.beige,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: url == null
          ? const Icon(Icons.fastfood_outlined, color: AppColors.muted, size: 28)
          : Image.network(
              url!,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.fastfood_outlined,
                color: AppColors.muted,
                size: 28,
              ),
            ),
    );
  }
}

class _EstadoBusquedaInicial extends StatelessWidget {
  const _EstadoBusquedaInicial();

  @override
  Widget build(BuildContext context) {
    return const _MensajeEstado(
      icon: Icons.search,
      titulo: 'Encuentra un producto',
      mensaje: 'Escribe al menos 3 caracteres o introduce un código de barras.',
    );
  }
}

class _EstadoSinResultados extends StatelessWidget {
  const _EstadoSinResultados();

  @override
  Widget build(BuildContext context) {
    return const _MensajeEstado(
      icon: Icons.inventory_2_outlined,
      titulo: 'No hay resultados',
      mensaje: 'Prueba con otro nombre o comprueba el código de barras.',
    );
  }
}

class _EstadoError extends StatelessWidget {
  final Object error;

  const _EstadoError({required this.error});

  @override
  Widget build(BuildContext context) {
    final mensaje = error is ProductoOffException
        ? (error as ProductoOffException).mensaje
        : 'No se ha podido consultar Open Food Facts. Inténtalo de nuevo.';
    return _MensajeEstado(
      icon: Icons.cloud_off_outlined,
      titulo: 'No se pudo completar la búsqueda',
      mensaje: mensaje,
    );
  }
}

class _MensajeEstado extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final String mensaje;

  const _MensajeEstado({
    required this.icon,
    required this.titulo,
    required this.mensaje,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: AppColors.muted),
            const SizedBox(height: 14),
            Text(
              titulo,
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.muted,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AtribucionOff extends StatelessWidget {
  const _AtribucionOff();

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
