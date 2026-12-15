class ProductoOff {
  final String barcode;
  final String? nombre;
  final String? marca;
  final String? imagen;
  final String? cantidad;
  final String? nutriscore;
  final double? kcalPor100g;
  final String? alergenos;
  final String? ingredientes;

  const ProductoOff({
    required this.barcode,
    this.nombre,
    this.marca,
    this.imagen,
    this.cantidad,
    this.nutriscore,
    this.kcalPor100g,
    this.alergenos,
    this.ingredientes,
  });
}
