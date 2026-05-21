import 'package:flutter/material.dart';
import '../database/entrega_db.dart'; // Asegúrate de que el path sea correcto
import '../models/entrega.dart';     // Asegúrate de que el path sea correcto
import 'package:intl/intl.dart';

class PantallaEntregas extends StatefulWidget {
  @override
  _PantallaEntregasState createState() => _PantallaEntregasState();
}

class _PantallaEntregasState extends State<PantallaEntregas> {
  late Future<List<Entrega>> _entregas;

  @override
  void initState() {
    super.initState();
    _cargarEntregas();
  }

  void _cargarEntregas() {
    _entregas = EntregaDatabase.obtenerEntregas();
  }

  String formatearFecha(DateTime fecha) {
    return DateFormat('dd/MM/yyyy – hh:mm a').format(fecha);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Historial de Entregas'),
      ),
      body: FutureBuilder<List<Entrega>>(
        future: _entregas,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error al cargar entregas'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No hay entregas registradas'));
          }

          final entregas = snapshot.data!;

          return ListView.builder(
            itemCount: entregas.length,
            itemBuilder: (context, index) {
              final entrega = entregas[index];

              return Card(
                margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding:
                  EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  leading: Icon(
                    entrega.estado == 'Entregado'
                        ? Icons.check_circle
                        : Icons.cancel,
                    color: entrega.estado == 'Entregado'
                        ? Colors.green
                        : Colors.red,
                    size: 32,
                  ),
                  title: Text(
                    entrega.cliente,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 4),
                      Text('Estado: ${entrega.estado}'),
                      if (entrega.estado == 'No entregado') ...[
                        if (entrega.motivoEspecifico!= null &&
                            entrega.motivoEspecifico!.isNotEmpty)
                          Text('Motivo: ${entrega.motivoEspecifico}'),
                        if (entrega.productoDevuelto != null &&
                            entrega.productoDevuelto!.isNotEmpty)
                          Text('Producto: ${entrega.productoDevuelto}'),
                      ],
                      if (entrega.ubicacion != null &&
                          entrega.ubicacion!.isNotEmpty)
                        Text('Ubicación: ${entrega.ubicacion}'),
                      Text('Fecha: ${formatearFecha(entrega.fecha)}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
