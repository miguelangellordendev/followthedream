import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:followthedream/core/database/app_database.dart';
import 'package:followthedream/core/domain/origen_producto.dart';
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

    final pendientes = await lista.obtenerTodos();
    expect(
      pendientes.where((item) => item.offBarcode != null).every(
            (item) => item.origen == OrigenProducto.openFoodFacts,
          ),
      isTrue,
    );
    expect(
      pendientes.where((item) => item.offBarcode == null).single.origen,
      OrigenProducto.manual,
    );
  });

  test('conserva el barcode y origen escaneado al pasar a despensa', () async {
    expect(await lista.anadirDesdeEscaner(leche), isTrue);
    final pendiente = (await lista.obtenerTodos()).single;

    expect(pendiente.origen, OrigenProducto.escaneado);
    expect(pendiente.offBarcode, leche.barcode);

    await lista.marcarComprado(pendiente.id);

    final items = await despensa.obtenerTodos();
    expect(items, hasLength(1));
    expect(items.single.producto.offBarcode, leche.barcode);
    expect(items.single.producto.nombre, leche.nombre);
    expect(items.single.origen, OrigenProducto.escaneado);
  });

  test('añadir escaneado directamente a despensa conserva el barcode', () async {
    await despensa.anadirDesdeEscaner(leche);
    await despensa.anadirDesdeEscaner(leche);

    final items = await despensa.obtenerTodos();
    expect(items, hasLength(2));
    expect(items[0].producto.id, items[1].producto.id);
    expect(
      items.every((item) => item.origen == OrigenProducto.escaneado),
      isTrue,
    );
    expect(items.every((item) => item.producto.offBarcode == leche.barcode), isTrue);
  });

  test('añadir OFF directamente crea entradas nuevas y reutiliza la ficha', () async {
    await despensa.anadirDesdeOff(leche);
    await despensa.anadirDesdeOff(leche);

    final items = await despensa.obtenerTodos();
    expect(items, hasLength(2));
    expect(items[0].producto.id, items[1].producto.id);
    expect(items.every((item) => item.cantidad == 1), isTrue);
    expect(items.every((item) => item.unidad == 'ud'), isTrue);
    expect(
      items.every((item) => item.origen == OrigenProducto.openFoodFacts),
      isTrue,
    );
    expect(items.every((item) => item.producto.offBarcode == leche.barcode), isTrue);
  });
}
