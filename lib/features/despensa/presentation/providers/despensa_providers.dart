import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../producto/domain/entities/producto.dart';
import '../../data/local/despensa_memoria_repositorio.dart';
import '../../domain/entities/despensa_item.dart';
import '../../domain/repositories/despensa_repositorio.dart';

final despensaRepositorioProvider = Provider<DespensaRepositorio>(
  (ref) => DespensaMemoriaRepositorio(),
);

class DespensaNotifier extends AsyncNotifier<List<DespensaItem>> {
  DespensaRepositorio get _repo => ref.read(despensaRepositorioProvider);

  @override
  Future<List<DespensaItem>> build() => _repo.obtenerTodos();

  Future<void> anadir(String nombre) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    await _repo.anadir(
      DespensaItem(id: id, producto: Producto(id: id, nombre: nombre)),
    );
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