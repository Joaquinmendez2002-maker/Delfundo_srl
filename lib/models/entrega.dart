class Entrega {
  final int? id;
  final String cliente;
  final String estado;
  final String? productoDevuelto;
  final String? causaDevolucion;
  final String? motivoEspecifico;
  final String? ubicacion;
  final DateTime fecha;

  Entrega({
    this.id,
    required this.cliente,
    required this.estado,
    this.productoDevuelto,
    this.causaDevolucion,
    this.motivoEspecifico,
    this.ubicacion,
    required this.fecha,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cliente': cliente,
      'estado': estado,
      'productoDevuelto': productoDevuelto,
      'causaDevolucion': causaDevolucion,
      'motivoEspecifico': motivoEspecifico,
      'ubicacion': ubicacion,
      'fecha': fecha.toIso8601String(),
    };
  }

  factory Entrega.fromMap(Map<String, dynamic> map) {
    return Entrega(
      id: map['id'],
      cliente: map['cliente'],
      estado: map['estado'],
      productoDevuelto: map['productoDevuelto'],
      causaDevolucion: map['causaDevolucion'],
      motivoEspecifico: map['motivoEspecifico'],
      ubicacion: map['ubicacion'],
      fecha: DateTime.parse(map['fecha']),
    );
  }
}
