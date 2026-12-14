import '../../../producto/domain/entities/producto.dart';

class DespensaItem {
  final String id;
  final Producto producto;
  final double cantidad;
  final String unidad;
  final DateTime? caducaEl;
  final DateTime? compradoEn;

  const DespensaItem({
    required this.id,
    required this.producto,
    this.cantidad = 1,
    this.unidad = 'ud',
    this.caducaEl,
    this.compradoEn,
  });
}