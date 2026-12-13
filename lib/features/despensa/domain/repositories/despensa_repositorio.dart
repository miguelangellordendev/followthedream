import '../entities/despensa_item.dart';

abstract class DespensaRepositorio {
  Future<List<DespensaItem>> obtenerTodos();
  Future<void> anadir(DespensaItem item);
  Future<void> actualizar(DespensaItem item);
  Future<void> eliminar(String id);
}