class Producto {
  final String id;
  final String nombre;
  final String? offBarcode; // null = producto custom

  const Producto({
    required this.id,
    required this.nombre,
    this.offBarcode,
  });

  bool get esCustom => offBarcode == null;
}