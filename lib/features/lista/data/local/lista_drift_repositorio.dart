import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart'
    hide Producto, DespensaItem, ListaPendiente;
import '../../../despensa/data/local/despensa_drift_repositorio.dart';
import '../../../despensa/domain/entities/despensa_item.dart';
import '../../../producto/domain/entities/producto.dart';
import '../../domain/entities/lista_pendiente.dart';
import '../../domain/repositories/lista_repositorio.dart';

class ListaDriftRepositorio implements ListaRepositorio {
  final AppDatabase _db;

  ListaDriftRepositorio(this._db);

  @override
  Future<List<ListaPendiente>> obtenerTodos() async {
    final query = _db.select(_db.listaPendientes)
      ..orderBy([(pendiente) => OrderingTerm.asc(pendiente.createdAt)]);
    final rows = await query.get();
    return rows
        .map((row) => ListaPendiente(
              id: row.id,
              nombre: row.nombre,
              creadoEn: row.createdAt,
            ))
        .toList();
  }

  @override
  Future<bool> anadir(String nombre) async {
    final limpio = nombre.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (limpio.isEmpty) return false;

    final nombreNormalizado = limpio.toLowerCase();

    return _db.transaction(() async {
      final duplicado = await (_db.select(_db.listaPendientes)
            ..where((pendiente) =>
                pendiente.nombreNormalizado.equals(nombreNormalizado)))
          .getSingleOrNull();
      if (duplicado != null) return false;

      await _db.into(_db.listaPendientes).insert(
            ListaPendientesCompanion.insert(
              id: const Uuid().v4(),
              nombre: limpio,
              nombreNormalizado: nombreNormalizado,
            ),
          );
      return true;
    });
  }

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
          producto: Producto(id: uuid.v4(), nombre: pendiente.nombre),
          compradoEn: DateTime.now(),
        ),
      );

      await (_db.delete(_db.listaPendientes)
            ..where((row) => row.id.equals(id)))
          .go();
    });
  }
}
