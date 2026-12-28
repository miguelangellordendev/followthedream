
import '../../../../core/database/app_database.dart';
import '../../domain/entities/producto_off.dart';

class ProductoLocalRepositorio {
  final AppDatabase _db;

  ProductoLocalRepositorio(this._db);

  Future<ProductoOff?> obtenerPorCodigoBarras(String barcode) async {
    final cronometro = Stopwatch()..start();

    final producto = await (_db.select(_db.productos)
          ..where((row) => row.offBarcode.equals(barcode)))
        .getSingleOrNull();


    if (producto != null) {
      return ProductoOff(barcode: barcode, nombre: producto.nombre);
    }

    final pendiente = await (_db.select(_db.listaPendientes)
          ..where((row) => row.offBarcode.equals(barcode)))
        .getSingleOrNull();


    if (pendiente != null) {
      return ProductoOff(barcode: barcode, nombre: pendiente.nombre);
    }

    return null;
  }
}
