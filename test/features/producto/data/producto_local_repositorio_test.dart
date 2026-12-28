import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:followthedream/core/database/app_database.dart';
import 'package:followthedream/features/producto/data/local/producto_local_repositorio.dart';

void main() {
  late AppDatabase db;
  late ProductoLocalRepositorio repositorio;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repositorio = ProductoLocalRepositorio(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('encuentra productos guardados en el catálogo por barcode', () async {
    await db.into(db.productos).insert(
          ProductosCompanion.insert(
            id: 'producto-1',
            nombre: 'Leche entera',
            offBarcode: const Value('8410000000012'),
          ),
        );

    final producto = await repositorio.obtenerPorCodigoBarras('8410000000012');

    expect(producto?.nombre, 'Leche entera');
    expect(producto?.barcode, '8410000000012');
  });

  test('encuentra pendientes locales por barcode', () async {
    await db.into(db.listaPendientes).insert(
          ListaPendientesCompanion.insert(
            id: 'pendiente-1',
            nombre: 'Café molido',
            nombreNormalizado: 'café molido',
            offBarcode: const Value('8410000000013'),
          ),
        );

    final producto = await repositorio.obtenerPorCodigoBarras('8410000000013');

    expect(producto?.nombre, 'Café molido');
    expect(producto?.barcode, '8410000000013');
  });

  test('devuelve null si el código no existe localmente', () async {
    expect(await repositorio.obtenerPorCodigoBarras('8410000000014'), isNull);
  });
}
