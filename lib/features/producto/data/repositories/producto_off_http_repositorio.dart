import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../domain/entities/producto_off.dart';
import '../../domain/constants/producto_off_constants.dart';
import '../../domain/exceptions/producto_off_exception.dart';
import '../../domain/repositories/producto_off_repositorio.dart';

class ProductoOffHttpRepositorio implements ProductoOffRepositorio {
  static const String userAgent = 'FollowTheDream/1.0 (contacto@dominio)';
  static const Duration timeout = Duration(seconds: 10);
  static const Duration intervaloMinimoBusqueda = Duration(seconds: 6);

  static const List<String> _campos = [
    'code',
    'product_name',
    'brands',
    'image_front_url',
    'image_url',
    'quantity',
    'nutriscore_grade',
    'nutriments',
    'allergens',
    'allergens_tags',
    'ingredients_text',
  ];

  final http.Client _client;
  final Uri _searchUri;
  final Uri _productsUri;
  DateTime? _siguienteBusqueda;
  DateTime? _siguienteConsultaProducto;
  Future<void> _colaBusqueda = Future<void>.value();
  Future<void> _colaConsultaProducto = Future<void>.value();
  final Map<String, ProductoOff> _cachePorCodigo = {};

  ProductoOffHttpRepositorio({
    required this._client,
    Uri? searchUri,
    Uri? productsUri,
  })  : _searchUri = searchUri ?? Uri.https('search.openfoodfacts.org', '/search'),
        _productsUri = productsUri ??
            Uri.https('world.openfoodfacts.org', '/api/v3.6/product');

  @override
  Future<List<ProductoOff>> buscar(String texto) async {
    final consulta = texto.trim();
    if (consulta.length < 3) return [];

    await _respetarIntervaloBusqueda();

    try {
      final response = await _client
          .post(
            _searchUri,
            headers: _headers,
            body: jsonEncode({
              'q': consulta,
              'page': 1,
              'page_size': 20,
              'langs': ['es', 'en'],
              'boost_phrase': true,
              'fields': _campos,
            }),
          )
          .timeout(timeout);

      _validarRespuesta(response);
      final json = _decodificar(response.body);
      final hits = json['hits'];
      if (hits is! List) {
        throw const ProductoOffApiException(
          'La respuesta de Open Food Facts no tiene el formato esperado.',
        );
      }

      final productos = hits
          .whereType<Map<String, dynamic>>()
          .map(_mapearProducto)
          .whereType<ProductoOff>()
          .toList(growable: false);
      for (final producto in productos) {
        if (_tieneInformacion(producto)) {
          _cachePorCodigo[producto.barcode] = producto;
        }
      }
      return productos;
    } on SocketException {
      throw const ProductoOffSinConexionException();
    } on http.ClientException {
      throw const ProductoOffSinConexionException();
    } on TimeoutException {
      throw const ProductoOffTimeoutException();
    }
  }

  @override
  Future<ProductoOff?> obtenerPorCodigoBarras(String barcode) async {
    final codigo = barcode.trim();
    final cronometro = Stopwatch()..start();
    developer.log('Inicio consulta OFF: $codigo', name: 'FollowTheDream.off');

    final almacenado = _cachePorCodigo[codigo];
    if (almacenado != null) {
      developer.log('Resultado obtenido de caché', name: 'FollowTheDream.off');
      if (!_tieneInformacion(almacenado)) {
        throw const ProductoOffSinDatosException();
      }
      return almacenado;
    }
    if (!productoOffCodigoBarrasPattern.hasMatch(codigo)) {
      throw const ProductoOffApiException(
        'El código de barras debe tener entre 8 y 14 dígitos.',
      );
    }

    final uri = _productsUri.replace(
      path: '${_productsUri.path}/$codigo',
      queryParameters: {'fields': _campos.join(',')},
    );

    try {
      developer.log('Esperando turno de consulta OFF', name: 'FollowTheDream.off');
      await _respetarIntervaloConsultaProducto();
      developer.log(
        'Espera terminada tras ${cronometro.elapsedMilliseconds} ms',
        name: 'FollowTheDream.off',
      );
      final tiempoRestante = timeout - cronometro.elapsed;
      if (tiempoRestante <= Duration.zero) {
        throw TimeoutException('La consulta ha superado el tiempo máximo.');
      }

      developer.log(
        'Iniciando GET; timeout restante: ${tiempoRestante.inMilliseconds} ms; URL: $uri',
        name: 'FollowTheDream.off',
      );
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(tiempoRestante);
      developer.log(
        'Respuesta HTTP ${response.statusCode} tras ${cronometro.elapsedMilliseconds} ms',
        name: 'FollowTheDream.off',
      );
      if (response.statusCode == 404) {
        throw const ProductoOffSinResultadosException();
      }
      _validarRespuesta(response);
      final json = _decodificar(response.body);
      final product = json['product'];
      final status = json['status'];

      if (status != 'success' || product is! Map<String, dynamic>) {
        throw const ProductoOffSinResultadosException();
      }

      final resultado = _mapearProducto(product, barcodeFallback: codigo);
      if (resultado == null) {
        throw const ProductoOffSinResultadosException();
      }
      if (!_tieneInformacion(resultado)) {
        throw const ProductoOffSinDatosException();
      }
      _cachePorCodigo[codigo] = resultado;
      developer.log(
        'Producto mapeado correctamente en ${cronometro.elapsedMilliseconds} ms',
        name: 'FollowTheDream.off',
      );
      return resultado;
    } on SocketException catch (error) {
      developer.log('SocketException tras ${cronometro.elapsedMilliseconds} ms: $error', name: 'FollowTheDream.off');
      throw const ProductoOffSinConexionException();
    } on http.ClientException catch (error) {
      developer.log('ClientException tras ${cronometro.elapsedMilliseconds} ms: $error', name: 'FollowTheDream.off');
      throw const ProductoOffSinConexionException();
    } on TimeoutException catch (error) {
      developer.log('Timeout tras ${cronometro.elapsedMilliseconds} ms: $error', name: 'FollowTheDream.off');
      throw const ProductoOffTimeoutException();
    } on ProductoOffException catch (error) {
      developer.log(
        'Consulta finalizada con ${error.runtimeType} tras ${cronometro.elapsedMilliseconds} ms',
        name: 'FollowTheDream.off',
      );
      rethrow;
    }
  }

  Map<String, String> get _headers => const {
        'User-Agent': userAgent,
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

  Future<void> _respetarIntervaloBusqueda() {
    final anterior = _colaBusqueda;
    final completado = Completer<void>();
    _colaBusqueda = completado.future;
    return () async {
      await anterior;
      try {
        final siguiente = _siguienteBusqueda;
        if (siguiente != null) {
          final espera = siguiente.difference(DateTime.now());
          if (espera > Duration.zero) await Future<void>.delayed(espera);
        }
        _siguienteBusqueda = DateTime.now().add(intervaloMinimoBusqueda);
      } finally {
        completado.complete();
      }
    }();
  }

  Future<void> _respetarIntervaloConsultaProducto() {
    final anterior = _colaConsultaProducto;
    final completado = Completer<void>();
    _colaConsultaProducto = completado.future;
    return () async {
      await anterior;
      try {
        final siguiente = _siguienteConsultaProducto;
        if (siguiente != null) {
          final espera = siguiente.difference(DateTime.now());
          if (espera > Duration.zero) await Future<void>.delayed(espera);
        }
        _siguienteConsultaProducto = DateTime.now().add(const Duration(seconds: 4));
      } finally {
        completado.complete();
      }
    }();
  }

  void _validarRespuesta(http.Response response) {
    if (response.statusCode == 429) {
      throw const ProductoOffApiException(
        'Se ha alcanzado temporalmente el límite de consultas de Open Food Facts. Espera un momento.',
      );
    }
    if (response.statusCode >= 500) {
      throw const ProductoOffApiException(
        'Open Food Facts no está disponible en este momento.',
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProductoOffApiException(
        'Open Food Facts ha rechazado la consulta (HTTP ${response.statusCode}).',
      );
    }
  }

  Map<String, dynamic> _decodificar(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      throw const ProductoOffApiException(
        'Open Food Facts ha devuelto una respuesta no válida.',
      );
    }
    throw const ProductoOffApiException(
      'Open Food Facts ha devuelto una respuesta no válida.',
    );
  }

  ProductoOff? _mapearProducto(
    Map<String, dynamic> json, {
    String? barcodeFallback,
  }) {
    final barcode = _texto(json['code']) ?? barcodeFallback;
    if (barcode == null || barcode.isEmpty) return null;

    final nutriments = json['nutriments'];
    final kcal = nutriments is Map<String, dynamic>
        ? _numero(nutriments['energy-kcal_100g'])
        : null;

    return ProductoOff(
      barcode: barcode,
      nombre: _texto(json['product_name']),
      marca: _textoFlexible(json['brands']),
      imagen: _texto(json['image_front_url']) ?? _texto(json['image_url']),
      cantidad: _texto(json['quantity']),
      nutriscore: _texto(json['nutriscore_grade']),
      kcalPor100g: kcal,
      alergenos: _textoAlergenos(json['allergens']) ??
          _textoAlergenos(json['allergens_tags']),
      ingredientes: _texto(json['ingredients_text']),
    );
  }

  bool _tieneInformacion(ProductoOff producto) {
    return producto.nombre != null ||
        producto.marca != null ||
        producto.imagen != null ||
        producto.cantidad != null ||
        producto.nutriscore != null ||
        producto.kcalPor100g != null ||
        producto.alergenos != null ||
        producto.ingredientes != null;
  }

  String? _texto(dynamic value) {
    if (value is! String) return null;
    final limpio = value.trim();
    return limpio.isEmpty ? null : limpio;
  }

  String? _textoAlergenos(dynamic value) {
    if (value is! String && value is! List) return null;
    final elementos = value is List ? value.whereType<String>() : (value as String).split(',');
    final alergenos = elementos
        .map((e) => e.trim().replaceFirst(RegExp(r'^[a-z]{2,3}:'), ''))
        .where((e) => e.isNotEmpty)
        .join(', ');
    return alergenos.isEmpty ? null : alergenos;
  }

  String? _textoFlexible(dynamic value) {
    if (value is String) return _texto(value);
    if (value is List) {
      final valores = value
          .whereType<String>()
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty);
      final texto = valores.join(', ');
      return texto.isEmpty ? null : texto;
    }
    return null;
  }

  double? _numero(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
