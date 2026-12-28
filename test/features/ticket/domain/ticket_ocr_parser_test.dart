import 'package:flutter_test/flutter_test.dart';
import 'package:followthedream/features/ticket/domain/ticket_ocr_parser.dart';

void main() {
  group('TicketOcrParser', () {
    final parser = TicketOcrParser();

    test('extrae productos y elimina precios finales', () {
      expect(parser.parse('SUPERMERCADO\nLECHE ENTERA 1L 1,25\nPAN DE MOLDE 2,10\nTOTAL 3,35\nPAGO TARJETA'), ['LECHE ENTERA 1L', 'PAN DE MOLDE']);
    });

    test('ignora líneas no relacionadas con productos y elimina duplicados', () {
      expect(parser.parse('TOTAL 2,00\nAgua mineral 0,50\nAgua mineral 0,50\nIVA 0,30'), ['Agua mineral']);
    });
  });
}
