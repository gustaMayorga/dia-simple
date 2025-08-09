import 'package:flutter/material.dart';

import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart'; // Importar para formatear la fecha
import '../models/client_create_model.dart'; // Usamos el modelo ClientCreate
import '../services/client_service.dart'; // Usamos ClientService

class AddClientScreen extends StatefulWidget {
  const AddClientScreen({super.key});

  @override
  State<AddClientScreen> createState() => _AddClientScreenState();
}

class _AddClientScreenState extends State<AddClientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController(); // Nuevo controlador para notas
  final _lastContactDateController = TextEditingController(); // Nuevo controlador para la fecha

  DateTime? _selectedLastContactDate; // Variable para almacenar la fecha seleccionada

  final ClientService _clientService = ClientService(); // Instancia de ClientService
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    _lastContactDateController.dispose();
    super.dispose();
  }

  

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedLastContactDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedLastContactDate) {
      setState(() {
        _selectedLastContactDate = picked;
        _lastContactDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final newClient = ClientCreate(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        lastContactDate: _selectedLastContactDate,
        totalRevenue: 0.0, // Se inicializa en 0.0, el backend lo manejará
      );

      try {
        await _clientService.createClient(newClient);
        Navigator.pop(context, true); // Devuelve true para indicar éxito
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al crear el cliente: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Añadir Nuevo Cliente'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: <Widget>[
              
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre del Cliente'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingrese un nombre';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingrese un email';
                  }
                  // Opcional: validación de formato de email
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                    return 'Por favor, ingrese un email válido';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Teléfono (Opcional)'),
                keyboardType: TextInputType.phone,
              ),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Notas (Opcional)'),
                maxLines: 3,
                keyboardType: TextInputType.multiline,
              ),
              TextFormField(
                controller: _lastContactDateController,
                decoration: InputDecoration(
                  labelText: 'Última Fecha de Contacto (Opcional)',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(context),
                  ),
                ),
                readOnly: true,
                onTap: () => _selectDate(context),
              ),
              const SizedBox(height: 20),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _submitForm,
                      child: const Text('Guardar Cliente'),
                    ),
            ]
          ),
        ),
      ),
    );
  }
}