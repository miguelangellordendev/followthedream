import '../../../producto/domain/entities/producto_off.dart';
import '../entities/lista_pendiente.dart';

abstract class ListaRepositorio {
  Future<List<ListaPendiente>> obtenerTodos();
  Future<bool> anadir(String nombre);
  Future<bool> anadirDesdeOff(ProductoOff producto);
  Future<bool> anadirDesdeEscaner(ProductoOff producto);
  Future<bool> anadirDesdeTicket(String nombre);
  Future<void> eliminar(String id);
  Future<void> marcarComprado(String id);
}
