enum OrigenProducto {
  manual('manual', 'Manual'),
  openFoodFacts('open_food_facts', 'Open Food Facts'),
  escaneado('escaneado', 'Escaneado'),
  ticket('ticket', 'Ticket');

  const OrigenProducto(this.valor, this.etiqueta);

  final String valor;
  final String etiqueta;

  static OrigenProducto fromStorage(String? valor) => values.firstWhere(
        (origen) => origen.valor == valor,
        orElse: () => OrigenProducto.manual,
      );
}
