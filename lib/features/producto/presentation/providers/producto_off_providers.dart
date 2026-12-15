import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../../core/database/database_provider.dart';
import '../../data/local/producto_local_repositorio.dart';
import '../../data/repositories/producto_off_http_repositorio.dart';
import '../../domain/entities/producto_off.dart';
import '../../domain/constants/producto_off_constants.dart';
import '../../domain/repositories/producto_off_repositorio.dart';

final productoOffHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final productoOffRepositorioProvider = Provider<ProductoOffRepositorio>((ref) {
  return ProductoOffHttpRepositorio(
    client: ref.watch(productoOffHttpClientProvider),
  );
});

final productoLocalRepositorioProvider = Provider<ProductoLocalRepositorio>(
  (ref) => ProductoLocalRepositorio(ref.watch(appDatabaseProvider)),
);

final productoLocalPorBarcodeProvider =
    FutureProvider.autoDispose.family<ProductoOff?, String>((ref, barcode) {
  return ref
      .watch(productoLocalRepositorioProvider)
      .obtenerPorCodigoBarras(barcode);
});

final productoOffBusquedaProvider =
    FutureProvider.autoDispose.family<List<ProductoOff>, String>((ref, consulta) {
  final repositorio = ref.watch(productoOffRepositorioProvider);
  if (productoOffCodigoBarrasPattern.hasMatch(consulta.trim())) {
    return repositorio.obtenerPorCodigoBarras(consulta.trim()).then(
          (producto) => producto == null ? <ProductoOff>[] : [producto],
        );
  }
  return repositorio.buscar(consulta);
});

final productoOffDetalleProvider =
    FutureProvider.autoDispose.family<ProductoOff?, String>((ref, barcode) {
  return ref.watch(productoOffRepositorioProvider).obtenerPorCodigoBarras(barcode);
});
