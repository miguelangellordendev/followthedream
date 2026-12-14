import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Productos extends Table {
  TextColumn get id => text()();
  TextColumn get nombre => text()();
  TextColumn get offBarcode => text().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class DespensaItems extends Table {
  TextColumn get id => text()();
  TextColumn get productoId => text().references(Productos, #id)();
  RealColumn get cantidad => real().withDefault(const Constant(1))();
  TextColumn get unidad => text().withDefault(const Constant('ud'))();
  DateTimeColumn get caducaEl => dateTime().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Productos, DespensaItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor], {bool cargarDatosDemo = false})
      : _cargarDatosDemo = cargarDatosDemo,
        super(executor ?? driftDatabase(name: 'despensa'));

  final bool _cargarDatosDemo;

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _crearTablaPendientes();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) await _crearTablaPendientes();
        },
        beforeOpen: (_) async {
          if (_cargarDatosDemo) await _insertarDatosDemoSiVacia();
        },
      );

  Future<void> _crearTablaPendientes() => customStatement('''
    CREATE TABLE IF NOT EXISTS lista_pendientes (
      id TEXT NOT NULL PRIMARY KEY,
      nombre TEXT NOT NULL,
      created_at TEXT NOT NULL
    )
  ''');

  Future<void> _insertarDatosDemoSiVacia() async {
    final totalDespensa = await (selectOnly(despensaItems)
          ..addColumns([despensaItems.id.count()]))
        .map((row) => row.read(despensaItems.id.count()) ?? 0)
        .getSingle();
    final pendientes = await customSelect(
      'SELECT COUNT(*) AS total FROM lista_pendientes',
    ).getSingle();
    if (totalDespensa > 0 || pendientes.read<int>('total') > 0) return;

    final ahora = DateTime.now();
    final mesPasado = DateTime(ahora.year, ahora.month - 1, 12);
    final compras = [
      ('demo-producto-1', 'Leche', ahora.subtract(const Duration(days: 1))),
      ('demo-producto-2', 'Huevos', ahora.subtract(const Duration(days: 3))),
      ('demo-producto-3', 'Arroz', mesPasado),
      ('demo-producto-4', 'Aceite de oliva', DateTime(2025, 12, 14)),
      ('demo-producto-5', 'Pasta', DateTime(2025, 12, 31)),
      ('demo-producto-6', 'Tomate', DateTime(2026, 1, 3)),
      ('demo-producto-7', 'Café', DateTime(2025, 6, 18)),
    ];

    await transaction(() async {
      for (var i = 0; i < compras.length; i++) {
        final compra = compras[i];
        await into(productos).insert(ProductosCompanion.insert(
          id: compra.$1,
          nombre: compra.$2,
        ));
        await into(despensaItems).insert(DespensaItemsCompanion.insert(
          id: 'demo-despensa-$i',
          productoId: compra.$1,
          createdAt: Value(compra.$3),
        ));
      }

      final fechaPendiente = ahora.toIso8601String();
      await customStatement(
        'INSERT INTO lista_pendientes (id, nombre, created_at) VALUES (?, ?, ?)',
        ['demo-pendiente-1', 'Pan', fechaPendiente],
      );
      await customStatement(
        'INSERT INTO lista_pendientes (id, nombre, created_at) VALUES (?, ?, ?)',
        ['demo-pendiente-2', 'Yogures', fechaPendiente],
      );
      await customStatement(
        'INSERT INTO lista_pendientes (id, nombre, created_at) VALUES (?, ?, ?)',
        ['demo-pendiente-3', 'Plátanos', fechaPendiente],
      );
    });
  }
}
