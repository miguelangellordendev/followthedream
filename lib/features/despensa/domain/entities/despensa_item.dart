import '../../../producto/domain/entities/producto.dart';

class DespensaItem {
  final String id;
  final Producto producto;
  final double cantidad;
  final String unidad; // ud, kg, g, l, ml
  final DateTime? caducaEl;

  const DespensaItem({
    required this.id,
    required this.producto,
    this.cantidad = 1,
    this.unidad = 'ud',
    this.caducaEl,
  });
}