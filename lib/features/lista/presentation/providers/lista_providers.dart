import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../../despensa/presentation/providers/despensa_providers.dart';
import '../../../producto/domain/entities/producto_off.dart';
import '../../data/local/lista_drift_repositorio.dart';
import '../../domain/entities/lista_pendiente.dart';
import '../../domain/repositories/lista_repositorio.dart';

final listaRepositorioProvider = Provider<ListaRepositorio>(
  (ref) => ListaDriftRepositorio(ref.watch(appDatabaseProvider)),
);

final listaPendienteProvider =
    AsyncNotifierProvider<ListaPendienteNotifier, List<ListaPendiente>>(
  ListaPendienteNotifier.new,
);

class ListaPendienteNotifier extends AsyncNotifier<List<ListaPendiente>> {
  ListaRepositorio get _repositorio => ref.read(listaRepositorioProvider);

  @override
  Future<List<ListaPendiente>> build() =>
      ref.watch(listaRepositorioProvider).obtenerTodos();

  Future<bool> anadir(String nombre) async {
    final anadido = await _repositorio.anadir(nombre);
    if (anadido) state = AsyncData(await _repositorio.obtenerTodos());
    return anadido;
  }

  Future<bool> anadirDesdeOff(ProductoOff producto) async {
    final anadido = await _repositorio.anadirDesdeOff(producto);
    if (anadido) state = AsyncData(await _repositorio.obtenerTodos());
    return anadido;
  }

  Future<bool> anadirDesdeEscaner(ProductoOff producto) async {
    final anadido = await _repositorio.anadirDesdeEscaner(producto);
    if (anadido) state = AsyncData(await _repositorio.obtenerTodos());
    return anadido;
  }

  Future<bool> anadirDesdeTicket(String nombre) async {
    final anadido = await _repositorio.anadirDesdeTicket(nombre);
    if (anadido) state = AsyncData(await _repositorio.obtenerTodos());
    return anadido;
  }

  Future<void> eliminar(String id) async {
    await _repositorio.eliminar(id);
    state = AsyncData(await _repositorio.obtenerTodos());
  }

  Future<void> marcarComprado(String id) async {
    await _repositorio.marcarComprado(id);
    ref.invalidate(despensaProvider);
    state = AsyncData(await _repositorio.obtenerTodos());
  }
}
