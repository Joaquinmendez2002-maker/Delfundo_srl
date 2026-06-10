import '../models/entrega.dart';

/// Versión compatible con Flutter Web (almacenamiento en memoria).
/// sqflite solo funciona en Android/iOS, no en Chrome.
class EntregaDatabase {
  static final List<Entrega> _entregas = [];
  static int _nextId = 1;

  /// Insertar una nueva entrega
  static Future<int> insertarEntrega(Entrega entrega) async {
    final nueva = Entrega(
      id: _nextId++,
      cliente: entrega.cliente,
      estado: entrega.estado,
      productoDevuelto: entrega.productoDevuelto,
      causaDevolucion: entrega.causaDevolucion,
      motivoEspecifico: entrega.motivoEspecifico,
      ubicacion: entrega.ubicacion,
      fecha: entrega.fecha,
    );
    _entregas.add(nueva);
    return nueva.id!;
  }

  /// Obtener todas las entregas
  static Future<List<Entrega>> obtenerEntregas() async {
    return List.from(_entregas);
  }

  /// Actualizar entrega existente
  static Future<int> actualizarEntrega(Entrega entrega) async {
    final index = _entregas.indexWhere((e) => e.id == entrega.id);
    if (index != -1) {
      _entregas[index] = entrega;
      return 1;
    }
    return 0;
  }

  /// Eliminar por ID
  static Future<void> eliminarPorId(int id) async {
    _entregas.removeWhere((e) => e.id == id);
  }

  /// Eliminar todo
  static Future<void> eliminarTodo() async {
    _entregas.clear();
    _nextId = 1;
  }
}