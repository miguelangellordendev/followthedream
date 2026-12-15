sealed class ProductoOffException implements Exception {
  final String mensaje;

  const ProductoOffException(this.mensaje);

  @override
  String toString() => mensaje;
}

final class ProductoOffSinConexionException extends ProductoOffException {
  const ProductoOffSinConexionException()
      : super('No hay conexión. Comprueba tu conexión a Internet.');
}

final class ProductoOffTimeoutException extends ProductoOffException {
  const ProductoOffTimeoutException()
      : super('Open Food Facts está tardando demasiado. Inténtalo de nuevo.');
}

final class ProductoOffSinResultadosException extends ProductoOffException {
  const ProductoOffSinResultadosException()
      : super('No se han encontrado productos con esos datos.');
}

final class ProductoOffSinDatosException extends ProductoOffException {
  const ProductoOffSinDatosException()
      : super('Este producto está registrado, pero todavía no tiene información disponible.');
}

final class ProductoOffApiException extends ProductoOffException {
  const ProductoOffApiException(super.mensaje);
}
