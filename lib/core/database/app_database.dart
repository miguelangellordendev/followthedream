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
  int get schemaVersion => 1;
}