import 'package:uuid/uuid.dart';

import '../../../../core/domain/origen_producto.dart';

import '../../../producto/domain/entities/producto.dart';
import '../../../producto/domain/entities/producto_off.dart';
import '../../domain/entities/despensa_item.dart';
import '../../domain/repositories/despensa_repositorio.dart';

class DespensaMemoriaRepositorio implements DespensaRepositorio {
  final List<DespensaItem> _items = [];

  @override
  Future<List<DespensaItem>> obtenerTodos() async => List.unmodifiable(_items);

  @override
  Future<void> anadir(DespensaItem item) async => _items.add(item);

  @override
  Future<void> anadirDesdeOff(ProductoOff productoOff) async {
    await _anadirDesdeProducto(productoOff, OrigenProducto.openFoodFacts);
  }

  @override
  Future<void> anadirDesdeEscaner(ProductoOff producto) async {
    await _anadirDesdeProducto(producto, OrigenProducto.escaneado);
  }

  @override
  Future<void> anadirDesdeTicket(String nombre) async {
    final limpio = nombre.trim().replaceAll(RegExp(r'\\s+'), ' ');
    if (limpio.isEmpty) return;
    _items.add(DespensaItem(
      id: const Uuid().v4(),
      producto: Producto(id: const Uuid().v4(), nombre: limpio),
      origen: OrigenProducto.ticket,
    ));
  }

  Future<void> _anadirDesdeProducto(
    ProductoOff productoOff,
    OrigenProducto origen,
  ) async {
    final barcode = productoOff.barcode.trim();
    final nombre = productoOff.nombre?.trim();
    final nombreFinal = nombre == null || nombre.isEmpty
        ? 'Producto sin nombre ($barcode)'
        : nombre;
    DespensaItem? existente;
    for (final item in _items) {
      if (barcode.isNotEmpty && item.producto.offBarcode == barcode) {
        existente = item;
        break;
      }
    }
    final producto = existente?.producto ??
        Producto(
          id: const Uuid().v4(),
          nombre: nombreFinal,
          offBarcode: barcode.isEmpty ? null : barcode,
        );

    _items.add(
      DespensaItem(
        id: const Uuid().v4(),
        producto: producto,
        origen: origen,
      ),
    );
  }

  @override
  Future<void> actualizar(DespensaItem item) async {
    final i = _items.indexWhere((e) => e.id == item.id);
    if (i != -1) _items[i] = item;
  }

  @override
  Future<void> eliminar(String id) async =>
      _items.removeWhere((e) => e.id == id);
}
