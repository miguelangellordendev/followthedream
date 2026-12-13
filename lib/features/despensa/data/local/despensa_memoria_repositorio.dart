import '../../domain/entities/despensa_item.dart';
import '../../domain/repositories/despensa_repositorio.dart';

class DespensaMemoriaRepositorio implements DespensaRepositorio {
  final List<DespensaItem> _items = [];

  @override
  Future<List<DespensaItem>> obtenerTodos() async => List.unmodifiable(_items);

  @override
  Future<void> anadir(DespensaItem item) async => _items.add(item);

  @override
  Future<void> actualizar(DespensaItem item) async {
    final i = _items.indexWhere((e) => e.id == item.id);
    if (i != -1) _items[i] = item;
  }

  @override
  Future<void> eliminar(String id) async =>
      _items.removeWhere((e) => e.id == id);
}