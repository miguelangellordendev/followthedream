import '../entities/producto_off.dart';

abstract interface class ProductoOffRepositorio {
  Future<List<ProductoOff>> buscar(String texto);

  Future<ProductoOff?> obtenerPorCodigoBarras(String barcode);
}
