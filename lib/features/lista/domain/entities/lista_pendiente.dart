class ListaPendiente {
  final String id;
  final String nombre;
  final DateTime creadoEn;
  final String? offBarcode;

  const ListaPendiente({
    required this.id,
    required this.nombre,
    required this.creadoEn,
    this.offBarcode,
  });
}
