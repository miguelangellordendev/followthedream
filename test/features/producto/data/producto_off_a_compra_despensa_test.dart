import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:followthedream/core/database/app_database.dart';
import 'package:followthedream/features/despensa/data/local/despensa_drift_repositorio.dart';
import 'package:followthedream/features/lista/data/local/lista_drift_repositorio.dart';
import 'package:followthedream/features/producto/domain/entities/producto_off.dart';

void main() {
  late AppDatabase db;
  late ListaDriftRepositorio lista;
  late DespensaDriftRepositorio despensa;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    lista = ListaDriftRepositorio(db);
    despensa = DespensaDriftRepositorio(db);
  });

  tearDown(() async {
    await db.close();
  });

  const leche = ProductoOff(
    barcode: '8410000000012',
    nombre: 'Leche entera',
  );

  test('deduplica pendientes OFF por barcode y manuales por nombre', () async {
    expect(await lista.anadirDesdeOff(leche), isTrue);
    expect(
      await lista.anadirDesdeOff(
        const ProductoOff(
          barcode: '8410000000012',
          nombre: 'Otro nombre',
        ),
      ),
      isFalse,
    );
    expect(
      await lista.anadirDesdeOff(
        const ProductoOff(
          barcode: '8410000000013',
          nombre: 'Leche entera',
        ),
      ),
      isTrue,
    );
    expect(await lista.anadir('Pan'), isTrue);
    expect(await lista.anadir('  PAN  '), isFalse);
  });

  test('conserva el barcode al pasar un pendiente OFF a despensa', () async {
    await lista.anadirDesdeOff(leche);
    final pendiente = (await lista.obtenerTodos()).single;

    await lista.marcarComprado(pendiente.id);

    final items = await despensa.obtenerTodos();
    expect(items, hasLength(1));
    expect(items.single.producto.offBarcode, leche.barcode);
    expect(items.single.producto.nombre, leche.nombre);
  });

  test('añadir OFF directamente crea entradas nuevas y reutiliza la ficha', () async {
    await despensa.anadirDesdeOff(leche);
    await despensa.anadirDesdeOff(leche);

    final items = await despensa.obtenerTodos();
    expect(items, hasLength(2));
    expect(items[0].producto.id, items[1].producto.id);
    expect(items.every((item) => item.cantidad == 1), isTrue);
    expect(items.every((item) => item.unidad == 'ud'), isTrue);
    expect(items.every((item) => item.producto.offBarcode == leche.barcode), isTrue);
  });
}
