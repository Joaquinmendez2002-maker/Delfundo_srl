import 'package:flutter/material.dart';
import '../database/entrega_db.dart';
import '../models/entrega.dart';
import '../widgets/entrega_form.dart'; //

class HistorialEntregasScreen extends StatefulWidget {
  const HistorialEntregasScreen({Key? key}) : super(key: key);

  @override
  State<HistorialEntregasScreen> createState() => _HistorialEntregasScreenState();
}

class _HistorialEntregasScreenState extends State<HistorialEntregasScreen> {
  List<Entrega> entregas = [];
  bool cargando = true;
  String? error;

  @override
  void initState() {
    super.initState();
    cargarEntregas();
  }

  Future<void> cargarEntregas() async {
    try {
      final datos = await EntregaDatabase.obtenerEntregas();
      setState(() {
        entregas = datos;
        cargando = false;
      });
    } catch (e) {
      setState(() {
        error = 'Error al cargar entregas: $e';
        cargando = false;
      });
    }
  }

  Future<void> eliminarEntrega(int id) async {
    await EntregaDatabase.eliminarPorId(id);
    await cargarEntregas();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Entrega eliminada')),
    );
  }

  Future<void> editarEntrega(Entrega entrega) async {
    final actualizado = await showModalBottomSheet<Entrega>(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: EntregaForm(entrega: entrega),
      ),
    );

    if (actualizado != null) {
      await cargarEntregas();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Entrega actualizada')),
      );
    }
  }

  Future<void> agregarEntrega() async {
    final nueva = await showModalBottomSheet<Entrega>(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: EntregaForm(),
      ),
    );

    if (nueva != null) {
      await cargarEntregas();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Entrega registrada')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Entregas'),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(child: Text(error!))
          : entregas.isEmpty
          ? const Center(child: Text('No hay entregas registradas.'))
          : ListView.builder(
        itemCount: entregas.length,
        itemBuilder: (context, index) {
          final entrega = entregas[index];
          return Card(
            margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              title: Text(entrega.cliente),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Estado: ${entrega.estado}'),
                  if (entrega.productoDevuelto != null)
                    Text('Producto devuelto: ${entrega.productoDevuelto}'),
                  if (entrega.motivoEspecifico != null)
                    Text('Motivo: ${entrega.motivoEspecifico}'),
                  if (entrega.ubicacion != null)
                    Text('Ubicación: ${entrega.ubicacion}'),
                  Text('Fecha: ${entrega.fecha.toLocal().toString().split(".")[0]}'),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => editarEntrega(entrega),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      final confirmar = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text('¿Eliminar entrega?'),
                          content: Text('Esta acción no se puede deshacer.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text('Cancelar'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: Text('Eliminar'),
                            ),
                          ],
                        ),
                      );
                      if (confirmar == true) {
                        eliminarEntrega(entrega.id!);
                      }
                    },
                  ),
                ],
              ),
              isThreeLine: true,
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: agregarEntrega,
        backgroundColor: Colors.green,
        child: Icon(Icons.add),
        tooltip: 'Registrar nueva entrega',
      ),
    );
  }
}