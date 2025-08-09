import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/income.dart';
import '../services/finance_service.dart';
import '../services/category_service.dart';
import '../services/client_service.dart';
import '../models/category.dart';
import '../models/client.dart';

class EditIncomeScreen extends StatefulWidget {
  final Income income;
  final int userId;

  const EditIncomeScreen({super.key, required this.income, required this.userId});

  @override
  State<EditIncomeScreen> createState() => _EditIncomeScreenState();
}

class _EditIncomeScreenState extends State<EditIncomeScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _descriptionController;
  late TextEditingController _amountController;
  late TextEditingController _dateController;
  late TextEditingController _dueDateController;
  late String? _selectedStatus;

  final FinanceService _financeService = FinanceService();
  final CategoryService _categoryService = CategoryService();
  final ClientService _clientService = ClientService();

  DateTime? _selectedDate;
  DateTime? _selectedDueDate;
  List<Category> _categories = [];
  Category? _selectedCategory;
  List<Client> _clients = [];
  Client? _selectedClient;

  final List<String> _statuses = ['pending', 'received'];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(text: widget.income.description);
    _amountController = TextEditingController(text: widget.income.amount.toString());
    _dateController = TextEditingController(text: widget.income.date);
    _dueDateController = TextEditingController(text: widget.income.dueDate ?? '');
    _selectedDate = DateTime.tryParse(widget.income.date);
    _selectedDueDate = DateTime.tryParse(widget.income.dueDate ?? '');
    _selectedStatus = widget.income.status;
    _fetchCategories();
    _fetchClients();
  }

  Future<void> _fetchCategories() async {
    try {
      final fetchedCategories = await _categoryService.getCategories();
      setState(() {
        _categories = fetchedCategories;
        _selectedCategory = _categories.firstWhere(
          (cat) => cat.id == widget.income.category?.id,
          orElse: () => _categories.first, // Fallback si no se encuentra la categoría
        );
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar categorías: ${e.toString()}')),
      );
    }
  }

  Future<void> _fetchClients() async {
    try {
      final fetchedClients = await _clientService.getClients();
      setState(() {
        _clients = fetchedClients;
        _selectedClient = _clients.firstWhere(
          (client) => client.id == widget.income.clientId,
          orElse: () => _clients.first, // Fallback si no se encuentra el cliente
        );
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar clientes: ${e.toString()}')),
      );
    }
  }

  Future<void> _selectDate(BuildContext context, TextEditingController controller, Function(DateTime) onDateSelected) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        onDateSelected(picked);
        controller.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final updatedIncome = Income(
        id: widget.income.id,
        amount: double.parse(_amountController.text),
        description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
        date: _dateController.text,
        dueDate: _dueDateController.text,
        status: _selectedStatus,
        userId: widget.userId,
        category: _selectedCategory,
        client: _selectedClient,
      );

      try {
        await _financeService.updateIncome(updatedIncome);
        Navigator.pop(context, true); // Devuelve true para indicar éxito
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al actualizar el ingreso: ${e.toString()}')),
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
          content: const Text('¿Está seguro de que desea eliminar este ingreso?'),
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
      _deleteIncome();
    }
  }

  void _deleteIncome() async {
    setState(() {
      _isLoading = true;
    });
    try {
      await _financeService.deleteIncome(widget.income.id);
      Navigator.pop(context, true); // Devuelve true para indicar éxito y recargar lista
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al eliminar el ingreso: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Ingreso'),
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
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingrese una descripción';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monto',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingrese un monto';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Por favor, ingrese un número válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _dateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Fecha',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(context, _dateController, (date) => _selectedDate = date),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor selecciona una fecha';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _dueDateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Fecha de Vencimiento (opcional)',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(context, _dueDateController, (date) => _selectedDueDate = date),
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Estado',
                  border: OutlineInputBorder(),
                ),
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
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor selecciona un estado';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              DropdownButtonFormField<Category>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Categoría (opcional)',
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((Category category) {
                  return DropdownMenuItem<Category>(
                    value: category,
                    child: Text(category.name),
                  );
                }).toList(),
                onChanged: (Category? newValue) {
                  setState(() {
                    _selectedCategory = newValue;
                  });
                },
              ),
              const SizedBox(height: 16.0),
              DropdownButtonFormField<Client>(
                value: _selectedClient,
                decoration: const InputDecoration(
                  labelText: 'Cliente (opcional)',
                  border: OutlineInputBorder(),
                ),
                items: _clients.map((Client client) {
                  return DropdownMenuItem<Client>(
                    value: client,
                    child: Text(client.name),
                  );
                }).toList(),
                onChanged: (Client? newValue) {
                  setState(() {
                    _selectedClient = newValue;
                  });
                },
              ),
              const SizedBox(height: 24.0),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                      ),
                      child: const Text('Guardar Cambios'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}