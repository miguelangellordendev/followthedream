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
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'despensa'));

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
      );

  Future<void> _crearTablaPendientes() => customStatement('''
    CREATE TABLE IF NOT EXISTS lista_pendientes (
      id TEXT NOT NULL PRIMARY KEY,
      nombre TEXT NOT NULL,
      created_at TEXT NOT NULL
    )
  ''');
}