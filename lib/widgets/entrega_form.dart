import 'package:flutter/material.dart';
import '../models/entrega.dart';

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
      _cliente  = widget.entrega!.cliente;
      _estado   = widget.entrega!.estado;
      _producto = widget.entrega!.productoDevuelto;
      _causa    = widget.entrega!.causaDevolucion;
      _motivo   = widget.entrega!.motivoEspecifico;
    }
  }

  // ✅ BUG CORREGIDO: el form solo construye el objeto y lo devuelve con pop().
  // La inserción/actualización la maneja home_screen.dart, NO el form.
  void _save() {
    if (_formKey.currentState!.validate()) {
      final entrega = Entrega(
        id: widget.entrega?.id,
        cliente: _cliente,
        estado: _estado,
        productoDevuelto: _estado == 'No entregado' ? _producto : null,
        causaDevolucion:  _estado == 'No entregado' ? _causa    : null,
        motivoEspecifico: _estado == 'No entregado' ? _motivo   : null,
        ubicacion: null,
        fecha: DateTime.now(),
      );
      Navigator.of(context).pop(entrega); // solo devuelve, NO guarda
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Indicador visual en la parte superior del sheet
              Container(
                width: 40, height: 4,
                margin: EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              Text(
                widget.entrega == null ? 'Nueva Entrega' : 'Editar Entrega',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[700],
                ),
              ),
              SizedBox(height: 16),

              // Cliente
              DropdownButtonFormField<String>(
                value: _cliente,
                decoration: InputDecoration(
                  labelText: 'Cliente',
                  prefixIcon: Icon(Icons.person_outline, color: Colors.green[600]),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.green.shade600, width: 2),
                  ),
                ),
                items: _clientes
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _cliente = v!),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Seleccione un cliente' : null,
              ),
              SizedBox(height: 12),

              // Estado
              DropdownButtonFormField<String>(
                value: _estado,
                decoration: InputDecoration(
                  labelText: 'Estado de entrega',
                  prefixIcon: Icon(Icons.local_shipping_outlined, color: Colors.green[600]),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.green.shade600, width: 2),
                  ),
                ),
                items: ['Entregado', 'No entregado']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() {
                  _estado  = v!;
                  _causa   = null;
                  _motivo  = null;
                  _producto = null;
                }),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Seleccione un estado' : null,
              ),

              // Campos extra solo si "No entregado"
              if (_estado == 'No entregado') ...[
                SizedBox(height: 12),

                // Producto devuelto
                DropdownButtonFormField<String>(
                  value: _producto,
                  decoration: InputDecoration(
                    labelText: 'Producto devuelto',
                    prefixIcon: Icon(Icons.inventory_2_outlined, color: Colors.red[400]),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.red.shade400, width: 2),
                    ),
                  ),
                  items: _productos
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) => setState(() => _producto = v),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Seleccione un producto' : null,
                ),
                SizedBox(height: 12),

                // Causa
                DropdownButtonFormField<String>(
                  value: _causa,
                  decoration: InputDecoration(
                    labelText: 'Causa de devolución',
                    prefixIcon: Icon(Icons.warning_amber_outlined, color: Colors.red[400]),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.red.shade400, width: 2),
                    ),
                  ),
                  items: _motivosPorCausa.keys
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() {
                    _causa  = v;
                    _motivo = null;
                  }),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Seleccione una causa' : null,
                ),

                // Motivo específico (solo si hay causa)
                if (_causa != null) ...[
                  SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _motivo,
                    decoration: InputDecoration(
                      labelText: 'Motivo específico',
                      prefixIcon: Icon(Icons.info_outline, color: Colors.red[400]),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.red.shade400, width: 2),
                      ),
                    ),
                    items: _motivosPorCausa[_causa]!
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) => setState(() => _motivo = v),
                    validator: (v) => v == null || v.isEmpty
                        ? 'Seleccione un motivo'
                        : null,
                  ),
                ],
              ],

              SizedBox(height: 24),

              // Botón Guardar
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: Icon(Icons.save_outlined, color: Colors.white),
                  label: Text(
                    'Guardar',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                    shadowColor: Colors.green.withOpacity(0.4),
                  ),
                ),
              ),
              SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}