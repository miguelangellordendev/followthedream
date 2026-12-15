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
  TextColumn get origen =>
      text().withDefault(const Constant('manual'))();

  @override
  Set<Column> get primaryKey => {id};
}

class ListaPendientes extends Table {
  TextColumn get id => text()();
  TextColumn get nombre => text()();
  TextColumn get nombreNormalizado => text()();
  TextColumn get offBarcode => text().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  TextColumn get origen =>
      text().withDefault(const Constant('manual'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Productos, DespensaItems, ListaPendientes])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor, bool cargarDatosDemo = false])
      : _cargarDatosDemo = cargarDatosDemo,
        super(executor ?? driftDatabase(name: 'despensa'));

  final bool _cargarDatosDemo;

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _crearIndicesUnicos();
        },
        onUpgrade: (m, from, to) async {
          // Reintroducir migraciones reales antes de distribuir la app a otros usuarios.
          await customStatement('DROP TABLE IF EXISTS despensa_items');
          await customStatement('DROP TABLE IF EXISTS lista_pendientes');
          await customStatement('DROP TABLE IF EXISTS productos');
          await m.createAll();
          await _crearIndicesUnicos();
        },
        beforeOpen: (_) async {
          if (_cargarDatosDemo) await _insertarDatosDemoSiVacia();
        },
      );

  Future<void> _crearIndicesUnicos() async {
    try {
      await customStatement('''
        CREATE UNIQUE INDEX IF NOT EXISTS productos_off_barcode_unique_idx
        ON productos (off_barcode)
        WHERE off_barcode IS NOT NULL
      ''');
      await customStatement('''
        CREATE UNIQUE INDEX IF NOT EXISTS lista_pendientes_off_barcode_unique_idx
        ON lista_pendientes (off_barcode)
        WHERE off_barcode IS NOT NULL
      ''');
      await customStatement('''
        CREATE UNIQUE INDEX IF NOT EXISTS lista_pendientes_manual_nombre_unique_idx
        ON lista_pendientes (nombre_normalizado)
        WHERE off_barcode IS NULL
      ''');
    } catch (error) {
      throw StateError(
        'No se pudieron crear los índices únicos de códigos de barras y '
        'nombres manuales. La migración se ha cancelado para evitar datos '
        'duplicados: $error',
      );
    }
  }

  Future<void> _insertarDatosDemoSiVacia() async {
    final totalProductos = await (selectOnly(productos)
          ..addColumns([productos.id.count()]))
        .map((row) => row.read(productos.id.count()) ?? 0)
        .getSingle();
    final totalDespensa = await (selectOnly(despensaItems)
          ..addColumns([despensaItems.id.count()]))
        .map((row) => row.read(despensaItems.id.count()) ?? 0)
        .getSingle();
    final totalPendientes = await (selectOnly(listaPendientes)
          ..addColumns([listaPendientes.id.count()]))
        .map((row) => row.read(listaPendientes.id.count()) ?? 0)
        .getSingle();
    if (totalProductos > 0 || totalDespensa > 0 || totalPendientes > 0) return;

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

      for (final nombre in ['Pan', 'Yogures', 'Plátanos']) {
        await into(listaPendientes).insert(
          ListaPendientesCompanion.insert(
            id: 'demo-pendiente-${nombre.toLowerCase()}',
            nombre: nombre,
            nombreNormalizado: nombre.toLowerCase(),
          ),
        );
      }
    });
  }
}
