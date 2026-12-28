import 'dart:developer' as developer;

import '../../../../core/database/app_database.dart';
import '../../domain/entities/producto_off.dart';

class ProductoLocalRepositorio {
  final AppDatabase _db;

  ProductoLocalRepositorio(this._db);

  Future<ProductoOff?> obtenerPorCodigoBarras(String barcode) async {
    final cronometro = Stopwatch()..start();
    developer.log('Inicio búsqueda local: $barcode', name: 'FollowTheDream.local');

    final producto = await (_db.select(_db.productos)
          ..where((row) => row.offBarcode.equals(barcode)))
        .getSingleOrNull();

    developer.log(
      'Consulta catálogo terminada en ${cronometro.elapsedMilliseconds} ms; encontrado: ${producto != null}',
      name: 'FollowTheDream.local',
    );

    if (producto != null) {
      return ProductoOff(barcode: barcode, nombre: producto.nombre);
    }

    final pendiente = await (_db.select(_db.listaPendientes)
          ..where((row) => row.offBarcode.equals(barcode)))
        .getSingleOrNull();

    developer.log(
      'Consulta pendientes terminada en ${cronometro.elapsedMilliseconds} ms; encontrado: ${pendiente != null}',
      name: 'FollowTheDream.local',
    );

    if (pendiente != null) {
      return ProductoOff(barcode: barcode, nombre: pendiente.nombre);
    }

    developer.log(
      'Búsqueda local finalizada sin resultado en ${cronometro.elapsedMilliseconds} ms',
      name: 'FollowTheDream.local',
    );
    return null;
  }
}
