import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart'
    hide Producto, DespensaItem;
import '../../../../core/domain/origen_producto.dart';
import '../../../producto/domain/entities/producto.dart';
import '../../../producto/domain/entities/producto_off.dart';
import '../../domain/entities/despensa_item.dart';
import '../../domain/repositories/despensa_repositorio.dart';

class DespensaDriftRepositorio implements DespensaRepositorio {
  final AppDatabase _db;

  DespensaDriftRepositorio(this._db);

  @override
  Future<List<DespensaItem>> obtenerTodos() async {
    final query = _db.select(_db.despensaItems).join([
      innerJoin(
        _db.productos,
        _db.productos.id.equalsExp(_db.despensaItems.productoId),
      ),
    ])
      ..orderBy([OrderingTerm.desc(_db.despensaItems.createdAt)]);

    final filas = await query.get();
    return filas.map((fila) {
      final item = fila.readTable(_db.despensaItems);
      final prod = fila.readTable(_db.productos);
      return DespensaItem(
        id: item.id,
        producto: Producto(
          id: prod.id,
          nombre: prod.nombre,
          offBarcode: prod.offBarcode,
        ),
        cantidad: item.cantidad,
        unidad: item.unidad,
        caducaEl: item.caducaEl,
        compradoEn: item.createdAt,
        origen: OrigenProducto.fromStorage(item.origen),
      );
    }).toList();
  }

  @override
  Future<void> anadir(DespensaItem item) async {
    await _db.transaction(() => anadirEnTransaccion(item));
  }

  @override
  Future<void> anadirDesdeOff(ProductoOff producto) {
    return _anadirDesdeProducto(producto, OrigenProducto.openFoodFacts);
  }

  @override
  Future<void> anadirDesdeEscaner(ProductoOff producto) {
    return _anadirDesdeProducto(producto, OrigenProducto.escaneado);
  }

  @override
  Future<void> anadirDesdeTicket(String nombre) {
    final limpio = nombre.trim().replaceAll(RegExp(r'\\s+'), ' ');
    if (limpio.isEmpty) return Future.value();
    final uuid = const Uuid();
    return anadir(DespensaItem(
      id: uuid.v4(),
      producto: Producto(id: uuid.v4(), nombre: limpio),
      origen: OrigenProducto.ticket,
    ));
  }

  Future<void> _anadirDesdeProducto(
    ProductoOff producto,
    OrigenProducto origen,
  ) async {
    final barcode = producto.barcode.trim();
    final nombre = producto.nombre?.trim();
    final nombreFinal =
        nombre == null || nombre.isEmpty ? 'Producto sin nombre ($barcode)' : nombre;
    final uuid = const Uuid();
    await _db.transaction(() => anadirEnTransaccion(
          DespensaItem(
            id: uuid.v4(),
            producto: Producto(
              id: uuid.v4(),
              nombre: nombreFinal,
              offBarcode: barcode.isEmpty ? null : barcode,
            ),
            origen: origen,
          ),
        ));
  }

  Future<void> anadirEnTransaccion(DespensaItem item) async {
    final barcode = item.producto.offBarcode?.trim();
    final productoExistente = barcode == null || barcode.isEmpty
        ? await _buscarProductoManual(item.producto.nombre)
        : await _buscarProductoPorBarcode(barcode);

    final productoId = productoExistente?.id ?? item.producto.id;

    if (productoExistente == null) {
      await _db.into(_db.productos).insert(
            ProductosCompanion.insert(
              id: item.producto.id,
              nombre: item.producto.nombre.trim(),
              offBarcode: Value(barcode == null || barcode.isEmpty
                  ? null
                  : barcode),
            ),
          );
    }

    await _db.into(_db.despensaItems).insert(
          DespensaItemsCompanion.insert(
            id: item.id,
            productoId: productoId,
            cantidad: Value(item.cantidad),
            unidad: Value(item.unidad),
            caducaEl: Value(item.caducaEl),
            origen: Value(item.origen.valor),
          ),
        );
  }

  Future<Producto?> _buscarProductoPorBarcode(String barcode) async {
    final producto = await (_db.select(_db.productos)
          ..where((producto) => producto.offBarcode.equals(barcode)))
        .getSingleOrNull();

    if (producto == null) return null;
    return Producto(
      id: producto.id,
      nombre: producto.nombre,
      offBarcode: producto.offBarcode,
    );
  }

  Future<Producto?> _buscarProductoManual(String nombre) async {
    final nombreNormalizado = _normalizarNombre(nombre);
    if (nombreNormalizado.isEmpty) return null;

    final productos = await (_db.select(_db.productos)
          ..where((producto) => producto.offBarcode.isNull()))
        .get();

    for (final producto in productos) {
      if (_normalizarNombre(producto.nombre) == nombreNormalizado) {
        return Producto(
          id: producto.id,
          nombre: producto.nombre,
          offBarcode: producto.offBarcode,
        );
      }
    }
    return null;
  }

  String _normalizarNombre(String nombre) =>
      nombre.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  @override
  Future<void> actualizar(DespensaItem item) async {
    await _db.transaction(() async {
      await (_db.update(_db.productos)
            ..where((t) => t.id.equals(item.producto.id)))
          .write(ProductosCompanion(
        nombre: Value(item.producto.nombre),
        offBarcode: Value(item.producto.offBarcode),
      ));
      await (_db.update(_db.despensaItems)..where((t) => t.id.equals(item.id)))
          .write(DespensaItemsCompanion(
        cantidad: Value(item.cantidad),
        unidad: Value(item.unidad),
        caducaEl: Value(item.caducaEl),
        origen: Value(item.origen.valor),
      ));
    });
  }

  @override
  Future<void> eliminar(String id) async {
    await (_db.delete(_db.despensaItems)..where((t) => t.id.equals(id))).go();
  }
}
