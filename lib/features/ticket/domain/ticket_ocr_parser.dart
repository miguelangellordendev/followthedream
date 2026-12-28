class TicketOcrParser {
  static const _ignorar = ['subtotal', 'total', 'iva', 'impuesto', 'tarjeta', 'efectivo', 'cambio', 'gracias', 'cliente', 'fecha', 'hora', 'cajero', 'ticket', 'descuento', 'ahorro', 'forma de pago', 'supermercado', 'mercadona', 'carrefour', 'lidl'];

  List<String> parse(String texto) {
    final resultado = <String>[];
    final vistos = <String>{};
    for (final linea in texto.split(RegExp(r'[\r\n]+'))) {
      var nombre = linea.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (nombre.length < 3 || !RegExp(r'[a-záéíóúñ]{2}', caseSensitive: false).hasMatch(nombre)) continue;
      if (_ignorar.any(nombre.toLowerCase().contains)) continue;
      nombre = nombre.replaceAll(RegExp(r'\s+[-*]?\s*\d+[,.]\d{2}\s*€?\s*$'), '').replaceAll(RegExp(r'^\d+\s*[xX]\s*'), '').trim();
      if (nombre.length < 3) continue;
      if (vistos.add(nombre.toLowerCase())) resultado.add(nombre);
    }
    return resultado;
  }
}
