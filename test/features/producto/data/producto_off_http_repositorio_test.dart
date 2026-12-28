import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:followthedream/features/producto/data/repositories/producto_off_http_repositorio.dart';
import 'package:followthedream/features/producto/domain/exceptions/producto_off_exception.dart';

void main() {
  group('ProductoOffHttpRepositorio', () {
    test('parsea resultados de búsqueda y solicita solo los campos necesarios', () async {
      late http.Request request;
      final client = MockClient((req) async {
        request = req;
        return http.Response(
          jsonEncode({
            'hits': [
              {
                'code': '3017620422003',
                'product_name': 'Nutella',
                'brands': ['Ferrero'],
                'image_front_url': 'https://images.example/nutella.jpg',
                'quantity': '400 g',
                'nutriscore_grade': 'e',
                'nutriments': {'energy-kcal_100g': 539},
                'allergens': ['en:milk', 'en:soybeans'],
                'ingredients_text': 'Sugar, palm oil, hazelnuts',
              },
            ],
          }),
          200,
        );
      });
      final repositorio = ProductoOffHttpRepositorio(
        client: client,
        searchUri: Uri.parse('https://search.example/search'),
      );

      final productos = await repositorio.buscar('nutella');

      expect(request.method, 'POST');
      expect(request.headers['User-Agent'], ProductoOffHttpRepositorio.userAgent);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['q'], 'nutella');
      expect(body['fields'], contains('nutriments'));
      expect(productos, hasLength(1));
      expect(productos.single.barcode, '3017620422003');
      expect(productos.single.nombre, 'Nutella');
      expect(productos.single.marca, 'Ferrero');
      expect(productos.single.kcalPor100g, 539);
      expect(productos.single.alergenos, 'milk, soybeans');
    });

    test('mantiene los campos opcionales a null cuando OFF no los devuelve', () async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'status': 'success',
            'product': {
              'code': '3017620422003',
              'product_name': 'Nutella',
              'brands': null,
              'image_front_url': null,
              'quantity': null,
              'nutriscore_grade': null,
              'nutriments': null,
              'allergens': null,
              'ingredients_text': null,
            },
          }),
          200,
        );
      });
      final repositorio = ProductoOffHttpRepositorio(
        client: client,
        productsUri: Uri.parse('https://products.example/api/v3.6/product'),
      );

      final producto = await repositorio.obtenerPorCodigoBarras('3017620422003');

      expect(producto, isNotNull);
      expect(producto!.nombre, 'Nutella');
      expect(producto.marca, isNull);
      expect(producto.imagen, isNull);
      expect(producto.cantidad, isNull);
      expect(producto.nutriscore, isNull);
      expect(producto.kcalPor100g, isNull);
      expect(producto.alergenos, isNull);
      expect(producto.ingredientes, isNull);
    });

    test('interpreta un HTTP 404 como producto no encontrado', () async {
      final client = MockClient((_) async => http.Response('', 404));
      final repositorio = ProductoOffHttpRepositorio(
        client: client,
        productsUri: Uri.parse('https://products.example/api/v3.6/product'),
      );

      await expectLater(
        repositorio.obtenerPorCodigoBarras('3017620422003'),
        throwsA(isA<ProductoOffSinResultadosException>()),
      );
    });

    test('distingue un producto registrado que todavía no tiene datos', () async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'status': 'success',
            'product': {'code': '3017620422003'},
          }),
          200,
        );
      });
      final repositorio = ProductoOffHttpRepositorio(
        client: client,
        productsUri: Uri.parse('https://products.example/api/v3.6/product'),
      );

      await expectLater(
        repositorio.obtenerPorCodigoBarras('3017620422003'),
        throwsA(isA<ProductoOffSinDatosException>()),
      );
    });
    test('traduce errores de red a un error de conexión', () async {
      final client = MockClient((_) async {
        throw const SocketException('Sin conexión');
      });
      final repositorio = ProductoOffHttpRepositorio(
        client: client,
        searchUri: Uri.parse('https://search.example/search'),
      );

      await expectLater(
        repositorio.buscar('leche'),
        throwsA(isA<ProductoOffSinConexionException>()),
      );
    });

    test('devuelve una lista vacía cuando la búsqueda no encuentra productos', () async {
      final client = MockClient((_) async {
        return http.Response(jsonEncode({'hits': []}), 200);
      });
      final repositorio = ProductoOffHttpRepositorio(
        client: client,
        searchUri: Uri.parse('https://search.example/search'),
      );

      expect(await repositorio.buscar('producto inexistente'), isEmpty);
    });
  });
}
