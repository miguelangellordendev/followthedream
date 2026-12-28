import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/domain/origen_producto.dart';
import '../../../../core/database/app_database.dart'
    hide Producto, DespensaItem, ListaPendiente;
import '../../../despensa/data/local/despensa_drift_repositorio.dart';
import '../../../despensa/domain/entities/despensa_item.dart';
import '../../../producto/domain/entities/producto.dart';
import '../../../producto/domain/entities/producto_off.dart';
import '../../domain/entities/lista_pendiente.dart';
import '../../domain/repositories/lista_repositorio.dart';

class ListaDriftRepositorio implements ListaRepositorio {
  final AppDatabase _db;

  ListaDriftRepositorio(this._db);

  @override
  Future<List<ListaPendiente>> obtenerTodos() async {
    final query = _db.select(_db.listaPendientes)
      ..orderBy([(pendiente) => OrderingTerm.desc(pendiente.createdAt)]);
    final rows = await query.get();
    return rows
        .map((row) => ListaPendiente(
              id: row.id,
              nombre: row.nombre,
              creadoEn: row.createdAt,
              offBarcode: row.offBarcode,
              origen: OrigenProducto.fromStorage(row.origen),
            ))
        .toList();
  }

  @override
  Future<bool> anadir(String nombre) async {
    final limpio = _normalizarTexto(nombre);
    if (limpio.isEmpty) return false;
    return _anadirPendiente(nombre: limpio, origen: OrigenProducto.manual);
  }

  @override
  Future<bool> anadirDesdeOff(ProductoOff producto) {
    return _anadirDesdeProducto(
      producto,
      OrigenProducto.openFoodFacts,
    );
  }

  @override
  Future<bool> anadirDesdeEscaner(ProductoOff producto) {
    return _anadirDesdeProducto(producto, OrigenProducto.escaneado);
  }

  @override
  Future<bool> anadirDesdeTicket(String nombre) {
    final limpio = _normalizarTexto(nombre);
    if (limpio.isEmpty) return Future.value(false);
    return _anadirPendiente(nombre: limpio, origen: OrigenProducto.ticket);
  }

  Future<bool> _anadirDesdeProducto(
    ProductoOff producto,
    OrigenProducto origen,
  ) async {
    final barcode = producto.barcode.trim();
    final nombre = _normalizarTexto(producto.nombre ?? '');
    final nombreFinal =
        nombre.isEmpty ? 'Producto sin nombre ($barcode)' : nombre;
    return _anadirPendiente(
      nombre: nombreFinal,
      offBarcode: barcode.isEmpty ? null : barcode,
      origen: origen,
    );
  }

  Future<bool> _anadirPendiente({
    required String nombre,
    String? offBarcode,
    required OrigenProducto origen,
  }) async {
    final nombreNormalizado = nombre.toLowerCase();
    return _db.transaction(() async {
      final barcode = offBarcode?.trim();
      final duplicado = barcode == null || barcode.isEmpty
          ? await (_db.select(_db.listaPendientes)
                ..where((pendiente) =>
                    pendiente.offBarcode.isNull() &
                    pendiente.nombreNormalizado.equals(nombreNormalizado)))
              .getSingleOrNull()
          : await (_db.select(_db.listaPendientes)
                ..where((pendiente) => pendiente.offBarcode.equals(barcode)))
              .getSingleOrNull();
      if (duplicado != null) return false;

      await _db.into(_db.listaPendientes).insert(
            ListaPendientesCompanion.insert(
              id: const Uuid().v4(),
              nombre: nombre,
              nombreNormalizado: nombreNormalizado,
              createdAt: Value(DateTime.now()),
              offBarcode: Value(barcode == null || barcode.isEmpty
                  ? null
                  : barcode),
              origen: Value(origen.valor),
            ),
          );
      return true;
    });
  }

  String _normalizarTexto(String texto) =>
      texto.trim().replaceAll(RegExp(r'\s+'), ' ');

  @override
  Future<void> eliminar(String id) async {
    await (_db.delete(_db.listaPendientes)
          ..where((pendiente) => pendiente.id.equals(id)))
        .go();
  }

  @override
  Future<void> marcarComprado(String id) async {
    await _db.transaction(() async {
      final pendiente = await (_db.select(_db.listaPendientes)
            ..where((row) => row.id.equals(id)))
          .getSingleOrNull();
      if (pendiente == null) return;

      final uuid = const Uuid();
      final repositorioDespensa = DespensaDriftRepositorio(_db);
      await repositorioDespensa.anadirEnTransaccion(
        DespensaItem(
          id: uuid.v4(),
          producto: Producto(
            id: uuid.v4(),
            nombre: pendiente.nombre,
            offBarcode: pendiente.offBarcode,
          ),
          compradoEn: DateTime.now(),
          origen: OrigenProducto.fromStorage(pendiente.origen),
        ),
      );

      await (_db.delete(_db.listaPendientes)
            ..where((row) => row.id.equals(id)))
          .go();
    });
  }
}
