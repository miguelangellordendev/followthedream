import '../../../../core/domain/origen_producto.dart';

class ListaPendiente {
  final String id;
  final String nombre;
  final DateTime creadoEn;
  final String? offBarcode;
  final OrigenProducto origen;

  const ListaPendiente({
    required this.id,
    required this.nombre,
    required this.creadoEn,
    this.offBarcode,
    this.origen = OrigenProducto.manual,
  });
}
