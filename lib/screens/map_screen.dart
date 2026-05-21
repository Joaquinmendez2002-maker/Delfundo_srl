import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:geocoding/geocoding.dart';

class MapScreen extends StatefulWidget {
  // Ya no recibimos parámetros, pues el destino será dinámico según selección
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Completer<GoogleMapController> _controller = Completer();

  LatLng? _origen;
  LatLng? _destino;
  Set<Polyline> _polylines = {};
  Set<Marker> _marcadores = {};

  // Lista de clientes y sus direcciones
  final Map<String, String> clientes = {
    'Cocoa Miel': 'Av. Javier Prado Este 4200, San Borja, Lima, Perú',
    'María Almenara': 'Plaza San Martín, Lima, Perú',
    'Mobistro': 'Av. Arequipa 1234, Lima, Perú',
  };

  String? clienteSeleccionado;

  @override
  void initState() {
    super.initState();
    _obtenerUbicacionActual();
  }

  Future<void> _obtenerUbicacionActual() async {
    try {
      LocationPermission permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied || permiso == LocationPermission.deniedForever) {
        permiso = await Geolocator.requestPermission();
        if (permiso != LocationPermission.whileInUse && permiso != LocationPermission.always) {
          print('Permisos de ubicación denegados');
          return;
        }
      }

      Position posicionActual = await Geolocator.getCurrentPosition();
      _origen = LatLng(posicionActual.latitude, posicionActual.longitude);

      setState(() {}); // Actualiza para mostrar el mapa con origen

    } catch (e) {
      print('Error al obtener ubicación: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al obtener ubicación: $e')),
      );
    }
  }

  Future<void> _actualizarDestinoYRuta() async {
    if (_origen == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Esperando obtener ubicación actual...')),
      );
      return;
    }
    if (clienteSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor selecciona un cliente')),
      );
      return;
    }

    try {
      // Obtener coordenadas del destino
      List<Location> lugares = await locationFromAddress(clientes[clienteSeleccionado]!);
      if (lugares.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo encontrar la dirección del cliente')),
        );
        return;
      }

      _destino = LatLng(lugares[0].latitude, lugares[0].longitude);

      // Crear marcadores
      _marcadores = {
        Marker(markerId: MarkerId("origen"), position: _origen!, infoWindow: InfoWindow(title: "Tú estás aquí")),
        Marker(markerId: MarkerId("destino"), position: _destino!, infoWindow: InfoWindow(title: clienteSeleccionado!)),
      };

      await _getRuta();

      setState(() {});

      // Mover cámara para mostrar ruta completa
      final controller = await _controller.future;
      controller.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(
              _origen!.latitude <= _destino!.latitude ? _origen!.latitude : _destino!.latitude,
              _origen!.longitude <= _destino!.longitude ? _origen!.longitude : _destino!.longitude,
            ),
            northeast: LatLng(
              _origen!.latitude > _destino!.latitude ? _origen!.latitude : _destino!.latitude,
              _origen!.longitude > _destino!.longitude ? _origen!.longitude : _destino!.longitude,
            ),
          ),
          100.0,
        ),
      );
    } catch (e) {
      print('Error al actualizar ruta: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar la ruta: $e')),
      );
    }
  }

  Future<void> _getRuta() async {
    if (_origen == null || _destino == null) return;

    final apiKey = 'AIzaSyB53WRxKrxfB4l9nHmsywK8M6i7SNVk7ss'; // Tu API Key
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/directions/json?origin=${_origen!.latitude},${_origen!.longitude}&destination=${_destino!.latitude},${_destino!.longitude}&key=$apiKey',
    );

    final respuesta = await http.get(url);
    final datos = json.decode(respuesta.body);

    if (datos['routes'].isEmpty) {
      print('No se encontraron rutas entre origen y destino.');
      return;
    }

    final puntos = datos['routes'][0]['overview_polyline']['points'];
    final List<LatLng> coordenadas = _decodePoly(puntos);

    setState(() {
      _polylines = {
        Polyline(
          polylineId: PolylineId("ruta"),
          points: coordenadas,
          color: Colors.green,
          width: 5,
        )
      };
    });
  }

  List<LatLng> _decodePoly(String poly) {
    List<LatLng> puntos = [];
    int index = 0, len = poly.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = poly.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = poly.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      puntos.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return puntos;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ruta hacia el cliente')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'Seleccionar Cliente',
                border: OutlineInputBorder(),
              ),
              value: clienteSeleccionado,
              items: clientes.keys.map((cliente) {
                return DropdownMenuItem(
                  value: cliente,
                  child: Text(cliente),
                );
              }).toList(),
              onChanged: (valor) {
                setState(() {
                  clienteSeleccionado = valor;
                });
                _actualizarDestinoYRuta();
              },
            ),
          ),
          Expanded(
            child: _origen == null
                ? Center(child: CircularProgressIndicator())
                : GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _origen!,
                zoom: 14,
              ),
              onMapCreated: (controller) => _controller.complete(controller),
              markers: _marcadores,
              polylines: _polylines,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
            ),
          ),
        ],
      ),
    );
  }
}