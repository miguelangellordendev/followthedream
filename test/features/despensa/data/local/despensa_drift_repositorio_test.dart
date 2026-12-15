import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:followthedream/core/domain/origen_producto.dart';
import 'package:followthedream/core/database/app_database.dart'
    hide Producto, DespensaItem;
import 'package:followthedream/features/despensa/data/local/despensa_drift_repositorio.dart';
import 'package:followthedream/features/despensa/domain/entities/despensa_item.dart';
import 'package:followthedream/features/producto/domain/entities/producto.dart';

void main() {
  late AppDatabase database;
  late DespensaDriftRepositorio repositorio;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repositorio = DespensaDriftRepositorio(database);
  });

  tearDown(() async {
    await database.close();
  });

  DespensaItem crearItem({
    required String itemId,
    required String productoId,
    required String nombre,
    String? barcode,
  }) {
    return DespensaItem(
      id: itemId,
      producto: Producto(
        id: productoId,
        nombre: nombre,
        offBarcode: barcode,
      ),
    );
  }

  test('reutiliza productos manuales con nombre normalizado', () async {
    await repositorio.anadir(crearItem(
      itemId: 'item-1',
      productoId: 'producto-1',
      nombre: ' Leche entera ',
    ));
    await repositorio.anadir(crearItem(
      itemId: 'item-2',
      productoId: 'producto-2',
      nombre: 'LECHE   ENTERA',
    ));

    final items = await repositorio.obtenerTodos();

    expect(items, hasLength(2));
    expect(items.map((item) => item.producto.id).toSet(), {'producto-1'});
    expect(await database.select(database.productos).get(), hasLength(1));
    expect(items.every((item) => item.origen == OrigenProducto.manual), isTrue);
  });

  test('reutiliza productos con el mismo código de barras', () async {
    await repositorio.anadir(crearItem(
      itemId: 'item-1',
      productoId: 'producto-1',
      nombre: 'Leche marca A',
      barcode: '841000000001',
    ));
    await repositorio.anadir(crearItem(
      itemId: 'item-2',
      productoId: 'producto-2',
      nombre: 'Nombre recibido diferente',
      barcode: '841000000001',
    ));

    final items = await repositorio.obtenerTodos();

    expect(items, hasLength(2));
    expect(items.map((item) => item.producto.id).toSet(), {'producto-1'});
    expect(await database.select(database.productos).get(), hasLength(1));
  });

  test('no mezcla productos con códigos de barras distintos', () async {
    await repositorio.anadir(crearItem(
      itemId: 'item-1',
      productoId: 'producto-1',
      nombre: 'Leche',
      barcode: '841000000001',
    ));
    await repositorio.anadir(crearItem(
      itemId: 'item-2',
      productoId: 'producto-2',
      nombre: 'Leche',
      barcode: '841000000002',
    ));

    expect(await database.select(database.productos).get(), hasLength(2));
  });

  test('eliminar una entrada conserva el producto y las otras entradas', () async {
    await repositorio.anadir(crearItem(
      itemId: 'item-1',
      productoId: 'producto-1',
      nombre: 'Leche',
    ));
    await repositorio.anadir(crearItem(
      itemId: 'item-2',
      productoId: 'producto-2',
      nombre: 'leche',
    ));

    await repositorio.eliminar('item-1');

    final items = await repositorio.obtenerTodos();
    final productos = await database.select(database.productos).get();

    expect(items, hasLength(1));
    expect(items.single.id, 'item-2');
    expect(productos, hasLength(1));
  });
  test('persiste el origen de ticket en cada entrada', () async {
    await repositorio.anadir(
      DespensaItem(
        id: 'item-ticket',
        producto: Producto(id: 'producto-ticket', nombre: 'Arroz'),
        origen: OrigenProducto.ticket,
      ),
    );

    final items = await repositorio.obtenerTodos();

    expect(items.single.origen, OrigenProducto.ticket);
  });

}
