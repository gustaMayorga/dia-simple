import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Importar para formatear la fecha
import '../models/client.dart';
import '../models/client_create_model.dart'; // Importar ClientCreate
import '../services/client_service.dart';
import '../models/appointment.dart';
import '../models/task.dart';
import '../models/income.dart';
import '../models/expense.dart';

class EditClientScreen extends StatefulWidget {
  final Client client;

  const EditClientScreen({super.key, required this.client});

  @override
  State<EditClientScreen> createState() => _EditClientScreenState();
}

class _EditClientScreenState extends State<EditClientScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _notesController; // Nuevo controlador para notas
  late TextEditingController _lastContactDateController; // Nuevo controlador para la fecha

  DateTime? _selectedLastContactDate; // Variable para almacenar la fecha seleccionada

  final ClientService _clientService = ClientService();
  bool _isLoading = false;

  // Listas para almacenar datos relacionados
  List<Appointment> _clientAppointments = [];
  List<Task> _clientTasks = [];
  List<Income> _clientIncomes = [];
  List<Expense> _clientExpenses = [];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.client.name);
    _emailController = TextEditingController(text: widget.client.email);
    _phoneController = TextEditingController(text: widget.client.phone);
    _notesController = TextEditingController(text: widget.client.notes); // Inicializar notas
    _selectedLastContactDate = widget.client.lastContactDate; // Inicializar fecha
    _lastContactDateController = TextEditingController(
      text: _selectedLastContactDate != null
          ? DateFormat('yyyy-MM-dd').format(_selectedLastContactDate!)
          : '',
    );
    _fetchClientRelatedData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    _lastContactDateController.dispose();
    super.dispose();
  }

  Future<void> _fetchClientRelatedData() async {
    try {
      final appointments = await _clientService.getClientAppointments(widget.client.id);
      final tasks = await _clientService.getClientTasks(widget.client.id);
      final incomes = await _clientService.getClientIncomes(widget.client.id);
      final expenses = await _clientService.getClientExpenses(widget.client.id);

      setState(() {
        _clientAppointments = appointments;
        _clientTasks = tasks;
        _clientIncomes = incomes;
        _clientExpenses = expenses;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar datos relacionados del cliente: ${e.toString()}')),
      );
    }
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

      final updatedClient = ClientCreate(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        lastContactDate: _selectedLastContactDate,
        totalRevenue: widget.client.totalRevenue, // Mantener el valor existente
      );

      try {
        await _clientService.updateClient(widget.client.id, updatedClient);
        Navigator.pop(context, true); // Devuelve true para indicar éxito
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al actualizar el cliente: $e')),
        );
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar Eliminación'),
          content: const Text('¿Está seguro de que desea eliminar este cliente?'),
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
      _deleteClient();
    }
  }

  void _deleteClient() async {
    setState(() {
      _isLoading = true;
    });
    try {
      await _clientService.deleteClient(widget.client.id);
      Navigator.pop(context, true); // Devuelve true para indicar éxito y recargar lista
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al eliminar el cliente: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Cliente'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context),
          ),
        ],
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
                      child: const Text('Guardar Cambios'),
                    ),
              const SizedBox(height: 20),
              // Sección de Historial de Interacciones
              _buildSectionTitle(context, 'Historial de Citas'),
              _buildRelatedDataList<Appointment>(_clientAppointments, 'No hay citas asociadas.', (item) => '${item.title} (${item.date})'),
              const SizedBox(height: 20),
              _buildSectionTitle(context, 'Historial de Tareas'),
              _buildRelatedDataList<Task>(_clientTasks, 'No hay tareas asociadas.', (item) => '${item.title} (${item.dueDate})'),
              const SizedBox(height: 20),
              _buildSectionTitle(context, 'Historial de Ingresos'),
              _buildRelatedDataList<Income>(_clientIncomes, 'No hay ingresos asociados.', (item) => '${item.description ?? 'Ingreso'}: \${item.amount.toStringAsFixed(2)} (${item.date})'),
              const SizedBox(height: 20),
              _buildSectionTitle(context, 'Historial de Gastos'),
              _buildRelatedDataList<Expense>(_clientExpenses, 'No hay gastos asociados.', (item) => '${item.description ?? 'Gasto'}: \${item.amount.toStringAsFixed(2)} (${item.date})'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }

  Widget _buildRelatedDataList<T>(List<T> data, String emptyMessage, String Function(T) displayFn) {
    if (data.isEmpty) {
      return Text(emptyMessage);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: data.map((item) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Text(displayFn(item)),
      )).toList(),
    );
  }
}
