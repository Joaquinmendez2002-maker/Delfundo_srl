import 'package:flutter/material.dart';
import '../models/entrega.dart';
import '../database/entrega_db.dart';

class EntregaForm extends StatefulWidget {
  final Entrega? entrega;

  EntregaForm({this.entrega});

  @override
  _EntregaFormState createState() => _EntregaFormState();
}

class _EntregaFormState extends State<EntregaForm> {
  final _formKey = GlobalKey<FormState>();

  String _cliente = 'Maria Almenara';
  String _estado = 'Entregado';
  String? _causa;
  String? _motivo;
  String? _producto;

  final _clientes = ['Maria Almenara', 'Cocoa Miel', 'Mobistro'];
  final _productos = ['Fresa', 'Lucuma', 'Mango', 'Chirimoya', 'Guanabana'];

  final Map<String, List<String>> _motivosPorCausa = {
    'Calidad': [
      'Bolsa dañada',
      'Producto en mal estado',
      'Diferente a lo solicitado',
      'Pelo encontrado',
      'Mal olor o sabor',
    ],
    'Falta de stock': [
      'Producto agotado',
      'Error en el picking',
      'No ingresado en inventario',
      'Pedido incompleto',
    ],
    'Accidente': [
      'Avería del vehículo',
      'Tráfico o desvíos',
      'Choque o incidente vial',
      'Problema con el conductor',
      'Huelga o protesta',
    ],
  };

  @override
  void initState() {
    super.initState();
    if (widget.entrega != null) {
      _cliente = widget.entrega!.cliente;
      _estado = widget.entrega!.estado;
      _producto = widget.entrega!.productoDevuelto;
      _causa = widget.entrega!.causaDevolucion;
      _motivo = widget.entrega!.motivoEspecifico;
    }
  }

  void _save() async {
    if (_formKey.currentState!.validate()) {
      final nueva = Entrega(
        id: widget.entrega?.id,
        cliente: _cliente,
        estado: _estado,
        productoDevuelto: _estado == 'No entregado' ? _producto : null,
        causaDevolucion: _estado == 'No entregado' ? _causa : null,        // ✅ correcto
        motivoEspecifico: _estado == 'No entregado' ? _motivo : null,      // ✅ correcto
        ubicacion: null,                                                   // si quieres agregar GPS luego
        fecha: DateTime.now(),
      );

      await EntregaDatabase.insertarEntrega(nueva);
      Navigator.of(context).pop(nueva);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _cliente,
                decoration: InputDecoration(labelText: 'Cliente'),
                items: _clientes
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _cliente = v!),
                validator: (value) =>
                value == null || value.isEmpty ? 'Seleccione un cliente' : null,
              ),
              SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _estado,
                decoration: InputDecoration(labelText: 'Estado de entrega'),
                items: ['Entregado', 'No entregado']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() {
                  _estado = v!;
                  _causa = null;
                  _motivo = null;
                }),
                validator: (value) =>
                value == null || value.isEmpty ? 'Seleccione un estado' : null,
              ),
              if (_estado == 'No entregado') ...[
                SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _producto,
                  decoration: InputDecoration(labelText: 'Producto devuelto'),
                  items: _productos
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) => setState(() => _producto = v),
                  validator: (value) =>
                  value == null || value.isEmpty ? 'Seleccione un producto' : null,
                ),
                SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _causa,
                  decoration: InputDecoration(labelText: 'Causa de devolución'),
                  items: _motivosPorCausa.keys
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() {
                    _causa = v;
                    _motivo = null;
                  }),
                  validator: (value) =>
                  value == null || value.isEmpty ? 'Seleccione una causa' : null,
                ),
                if (_causa != null) ...[
                  SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _motivo,
                    decoration: InputDecoration(labelText: 'Motivo específico'),
                    items: _motivosPorCausa[_causa]!
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) => setState(() => _motivo = v),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Seleccione un motivo'
                        : null,
                  ),
                ]
              ],
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: Text("Guardar"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}