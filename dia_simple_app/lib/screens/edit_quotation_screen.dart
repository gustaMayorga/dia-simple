import 'package:flutter/material.dart';
import '../models/quotation_model.dart';
import '../services/api_service.dart';

class EditQuotationScreen extends StatefulWidget {
  final Quotation quotation;

  const EditQuotationScreen({super.key, required this.quotation});

  @override
  State<EditQuotationScreen> createState() => _EditQuotationScreenState();
}

class _EditQuotationScreenState extends State<EditQuotationScreen> {
  late String? _selectedStatus;

  final ApiService apiService = ApiService();
  bool _isLoading = false;

  final List<String> _statuses = ['Pendiente', 'Aceptada', 'Rechazada'];

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.quotation.status;
  }

  void _updateStatus() async {
    if (_selectedStatus == null || _selectedStatus == widget.quotation.status) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione un estado diferente para actualizar.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await apiService.updateQuotation(widget.quotation.id, _selectedStatus!);
      Navigator.pop(context, true); // Devuelve true para indicar éxito
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al actualizar el estado: $e')),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar Eliminación'),
          content: const Text('¿Está seguro de que desea eliminar esta cotización?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      _deleteQuotation();
    }
  }

  void _deleteQuotation() async {
    setState(() {
      _isLoading = true;
    });
    try {
      await apiService.deleteQuotation(widget.quotation.id);
      Navigator.pop(context, true); // Devuelve true para indicar éxito y recargar lista
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al eliminar la cotización: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Cotización'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: <Widget>[
            Text('Descripción: ${widget.quotation.description}', style: const TextStyle(fontSize: 18)),
            Text('Monto: \$${widget.quotation.amount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18)),
            Text('Fecha: ${widget.quotation.date.toLocal().toString().split(' ').first}', style: const TextStyle(fontSize: 18)),
            Text('Cliente ID: ${widget.quotation.clientId}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(labelText: 'Estado'),
              items: _statuses.map((String status) {
                return DropdownMenuItem<String>(
                  value: status,
                  child: Text(status),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedStatus = newValue;
                });
              },
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _updateStatus,
                    child: const Text('Actualizar Estado'),
                  ),
          ],
        ),
      ),
    );
  }
}
