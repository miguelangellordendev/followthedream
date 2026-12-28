import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/database_provider.dart';
import '../../../producto/domain/entities/producto.dart';
import '../../../producto/domain/entities/producto_off.dart';
import '../../data/local/despensa_drift_repositorio.dart';
import '../../domain/entities/despensa_item.dart';
import '../../domain/repositories/despensa_repositorio.dart';

final despensaRepositorioProvider = Provider<DespensaRepositorio>(
  (ref) => DespensaDriftRepositorio(ref.watch(appDatabaseProvider)),
);

class DespensaNotifier extends AsyncNotifier<List<DespensaItem>> {
  DespensaRepositorio get _repo => ref.read(despensaRepositorioProvider);

  @override
  Future<List<DespensaItem>> build() => _repo.obtenerTodos();

  Future<void> anadir(String nombre) async {
    const uuid = Uuid();
    await _repo.anadir(
      DespensaItem(
        id: uuid.v4(),
        producto: Producto(id: uuid.v4(), nombre: nombre),
      ),
    );
    state = AsyncData(await _repo.obtenerTodos());
  }

  Future<void> anadirDesdeOff(ProductoOff producto) async {
    await _repo.anadirDesdeOff(producto);
    state = AsyncData(await _repo.obtenerTodos());
  }

  Future<void> anadirDesdeEscaner(ProductoOff producto) async {
    await _repo.anadirDesdeEscaner(producto);
    state = AsyncData(await _repo.obtenerTodos());
  }

  Future<void> anadirDesdeTicket(String nombre) async {
    await _repo.anadirDesdeTicket(nombre);
    state = AsyncData(await _repo.obtenerTodos());
  }

  Future<void> eliminar(String id) async {
    await _repo.eliminar(id);
    state = AsyncData(await _repo.obtenerTodos());
  }
}

final despensaProvider =
    AsyncNotifierProvider<DespensaNotifier, List<DespensaItem>>(
  DespensaNotifier.new,
);
