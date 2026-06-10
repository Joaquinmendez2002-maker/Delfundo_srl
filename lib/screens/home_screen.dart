import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '/widgets/entrega_form.dart';
import '../models/entrega.dart';
import 'map_screen.dart';
import 'historial_entregas_screen.dart';
import '../database/entrega_db.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Entrega> _entregas = [];
  StreamSubscription<Position>? _positionSubscription;
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _checkPermissionsAndInit();
    _cargarEntregas();
  }

  void _cargarEntregas() async {
    final data = await EntregaDatabase.obtenerEntregas();
    setState(() => _entregas = data);
  }

  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor, activa el servicio de ubicación')),
      );
      return false;
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Permiso de ubicación denegado')),
        );
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Permiso denegado permanentemente. Habilítalo desde configuración.'),
        ),
      );
      return false;
    }
    return true;
  }

  void _checkPermissionsAndInit() async {
    bool hasPermission = await _handleLocationPermission();
    if (hasPermission) _initLocationStream();
  }

  void _initLocationStream() {
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position position) {
      setState(() => _currentPosition = position);
    });
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }

  void _openForm({Entrega? entrega}) async {
    final result = await showModalBottomSheet<Entrega>(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: EntregaForm(entrega: entrega),
          ),
        ),
      ),
    );

    if (result != null) {
      // ✅ BUG CORREGIDO: solo home_screen guarda en DB, no el form
      if (result.id == null) {
        // Nueva entrega
        await EntregaDatabase.insertarEntrega(result);
      } else {
        // Editar entrega existente
        await EntregaDatabase.actualizarEntrega(result);
      }

      // Recargar lista desde la fuente de verdad
      _cargarEntregas();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.id == null
              ? '✅ Entrega registrada con éxito'
              : '✅ Entrega actualizada'),
          backgroundColor: Colors.green[700],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    int totalEntregados    = _entregas.where((e) => e.estado == 'Entregado').length;
    int totalNoEntregados  = _entregas.where((e) => e.estado == 'No entregado').length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Gestión de Entregas',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green.shade700,
        elevation: 6,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // Ubicación
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.shade200.withOpacity(0.5),
                    blurRadius: 8, offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: _currentPosition != null
                    ? Text(
                        'Ubicación actual:\nLat: ${_currentPosition!.latitude.toStringAsFixed(6)}  |  Lng: ${_currentPosition!.longitude.toStringAsFixed(6)}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.green.shade900,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : Text(
                        'Obteniendo ubicación...',
                        style: TextStyle(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          color: Colors.green.shade700,
                        ),
                      ),
              ),
            ),

            // Contadores
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildCounterCard('Entregados', totalEntregados, Colors.green.shade400),
                  _buildCounterCard('No entregados', totalNoEntregados, Colors.red.shade300),
                ],
              ),
            ),
            SizedBox(height: 12),

            // Botones de navegación
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      if (_currentPosition == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Ubicación aún no disponible')),
                        );
                        return;
                      }
                      if (_entregas.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('No hay entregas registradas')),
                        );
                        return;
                      }
                      Navigator.push(context,
                          MaterialPageRoute(builder: (_) => MapScreen()));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    icon: Icon(Icons.map),
                    label: Text('Ver en mapa'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => HistorialEntregasScreen())),
                  icon: Icon(Icons.list_alt),
                  label: Text('Ver historial entregas'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade800,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                ),
              ),
            ),

            // Lista de entregas
            Expanded(
              child: _entregas.isEmpty
                  ? Center(
                      child: Text(
                        'No hay entregas registradas.\nPresiona + para agregar.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      separatorBuilder: (_, __) => SizedBox(height: 10),
                      itemCount: _entregas.length,
                      itemBuilder: (context, index) {
                        final entrega = _entregas[index];
                        return Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15)),
                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            leading: Icon(
                              entrega.estado == 'Entregado'
                                  ? Icons.check_circle_outline
                                  : Icons.cancel_outlined,
                              color: entrega.estado == 'Entregado'
                                  ? Colors.green
                                  : Colors.red,
                              size: 32,
                            ),
                            title: Text(entrega.cliente,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 18)),
                            subtitle: entrega.estado == 'Entregado'
                                ? Text('Estado: Entregado',
                                    style: TextStyle(color: Colors.green.shade700))
                                : Text(
                                    'No entregado\nMotivo: ${entrega.motivoEspecifico ?? '-'}\nProducto: ${entrega.productoDevuelto ?? '-'}',
                                    style: TextStyle(color: Colors.red.shade700),
                                  ),
                            trailing: Icon(Icons.edit, color: Colors.green.shade700),
                            onTap: () => _openForm(entrega: entrega),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green.shade700,
        elevation: 6,
        onPressed: () => _openForm(),
        child: Icon(Icons.add, size: 32),
      ),
    );
  }

  Widget _buildCounterCard(String label, int count, Color color) {
    return Container(
      width: 140,
      padding: EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(count.toString(),
              style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: color)),
          SizedBox(height: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: color)),
        ],
      ),
    );
  }
}