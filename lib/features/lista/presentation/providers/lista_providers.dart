import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/database_provider.dart';
import '../../../despensa/data/local/despensa_drift_repositorio.dart';
import '../../../despensa/domain/entities/despensa_item.dart';
import '../../../despensa/presentation/providers/despensa_providers.dart';
import '../../../producto/domain/entities/producto.dart';
import '../../domain/entities/lista_pendiente.dart';

final listaPendienteProvider =
    AsyncNotifierProvider<ListaPendienteNotifier, List<ListaPendiente>>(
  ListaPendienteNotifier.new,
);

class ListaPendienteNotifier extends AsyncNotifier<List<ListaPendiente>> {
  @override
  Future<List<ListaPendiente>> build() async {
    final db = ref.watch(appDatabaseProvider);
    final rows = await db.customSelect(
      'SELECT id, nombre, created_at FROM lista_pendientes ORDER BY created_at ASC',
    ).get();
    return rows.map((row) => ListaPendiente(
      id: row.read<String>('id'),
      nombre: row.read<String>('nombre'),
      creadoEn: DateTime.parse(row.read<String>('created_at')),
    )).toList();
  }

  Future<void> anadir(String nombre) async {
    final limpio = nombre.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (limpio.isEmpty) return;
    final db = ref.read(appDatabaseProvider);
    final existentes = await db.customSelect(
      'SELECT nombre FROM lista_pendientes',
    ).get();
    if (existentes.any((row) =>
        row.read<String>('nombre').toLowerCase() == limpio.toLowerCase())) {
      return;
    }
    await db.customStatement(
      'INSERT INTO lista_pendientes (id, nombre, created_at) VALUES (?, ?, ?)',
      [Variable.withString(const Uuid().v4()), Variable.withString(limpio), Variable.withString(DateTime.now().toIso8601String())],
    );
    await _recargar();
  }

  Future<void> eliminar(String id) async {
    await ref.read(appDatabaseProvider).customStatement(
      'DELETE FROM lista_pendientes WHERE id = ?', [Variable.withString(id)],
    );
    await _recargar();
  }

  Future<void> marcarComprado(String id) async {
    final db = ref.read(appDatabaseProvider);
    final rows = await db.customSelect(
      'SELECT id, nombre FROM lista_pendientes WHERE id = ?',
      variables: [Variable.withString(id)],
    ).get();
    if (rows.isEmpty) return;
    final nombre = rows.first.read<String>('nombre');
    const uuid = Uuid();
    final repositorio = DespensaDriftRepositorio(db);
    await repositorio.anadir(DespensaItem(
      id: uuid.v4(),
      producto: Producto(id: uuid.v4(), nombre: nombre),
      compradoEn: DateTime.now(),
    ));
    await db.customStatement(
      'DELETE FROM lista_pendientes WHERE id = ?', [Variable.withString(id)],
    );
    ref.invalidate(despensaProvider);
    await _recargar();
  }

  Future<void> _recargar() async {
    final db = ref.read(appDatabaseProvider);
    final rows = await db.customSelect(
      'SELECT id, nombre, created_at FROM lista_pendientes ORDER BY created_at ASC',
    ).get();
    state = AsyncData(rows.map((row) => ListaPendiente(
      id: row.read<String>('id'),
      nombre: row.read<String>('nombre'),
      creadoEn: DateTime.parse(row.read<String>('created_at')),
    )).toList());
  }
}