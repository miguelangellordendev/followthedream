import '../../../producto/domain/entities/producto_off.dart';
import '../entities/despensa_item.dart';

abstract class DespensaRepositorio {
  Future<List<DespensaItem>> obtenerTodos();
  Future<void> anadir(DespensaItem item);
  Future<void> anadirDesdeOff(ProductoOff producto);
  Future<void> anadirDesdeEscaner(ProductoOff producto);
  Future<void> anadirDesdeTicket(String nombre);
  Future<void> actualizar(DespensaItem item);
  Future<void> eliminar(String id);
}
