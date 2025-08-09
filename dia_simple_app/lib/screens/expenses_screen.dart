import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/finance_service.dart';
import '../models/expense.dart';
import 'add_expense_screen.dart';
import 'edit_expense_screen.dart';

class ExpensesScreen extends StatefulWidget {
  final int userId;
  const ExpensesScreen({super.key, required this.userId});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  late Future<List<Expense>> futureExpenses;
  final FinanceService _financeService = FinanceService();
  final TextEditingController _searchController = TextEditingController();
  String? _selectedStatusFilter;
  DateTime? _selectedDateStartFilter;
  DateTime? _selectedDateEndFilter;
  bool _isLoading = false;

  final List<String> _statusOptions = ['all', 'pending', 'paid'];

  @override
  void initState() {
    super.initState();
    _fetchExpenses();
  }

  void _fetchExpenses({
    String? description,
    String? status,
    String? dateStart,
    String? dateEnd,
  }) {
    setState(() {
      _isLoading = true;
    });
    _financeService.getExpenses(
      description: description,
      status: status,
      dateStart: dateStart,
      dateEnd: dateEnd,
    ).then((expenses) {
      setState(() {
        futureExpenses = Future.value(expenses);
        _isLoading = false;
      });
    }).catchError((error) {
      setState(() {
        _isLoading = false;
        print('Error al cargar egresos: $error');
      });
    });
  }

  void _onSearchChanged(String text) {
    _fetchExpenses(description: text); // Busca por descripción
  }

  Future<void> _selectDate(BuildContext context, Function(DateTime) onDateSelected) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      onDateSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Egresos'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight * 2.5), // Ajusta la altura
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar egresos por descripción...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _fetchExpenses();
                      },
                    ),
                  ),
                  onChanged: _onSearchChanged,
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedStatusFilter,
                        decoration: const InputDecoration(
                          labelText: 'Estado',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        items: _statusOptions.map((String status) {
                          return DropdownMenuItem<String>(
                            value: status,
                            child: Text(status == 'all' ? 'Todos' : (status == 'pending' ? 'Pendiente' : 'Pagado')),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedStatusFilter = newValue;
                            _fetchExpenses(
                              status: newValue == 'all' ? null : newValue,
                            );
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: TextFormField(
                        readOnly: true,
                        controller: TextEditingController(text: _selectedDateStartFilter == null ? '' : DateFormat('yyyy-MM-dd').format(_selectedDateStartFilter!)),
                        decoration: InputDecoration(
                          labelText: 'Fecha Desde',
                          border: const OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.calendar_today),
                            onPressed: () => _selectDate(context, (date) {
                              setState(() {
                                _selectedDateStartFilter = date;
                                _fetchExpenses(dateStart: DateFormat('yyyy-MM-dd').format(date));
                              });
                            }),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: TextFormField(
                        readOnly: true,
                        controller: TextEditingController(text: _selectedDateEndFilter == null ? '' : DateFormat('yyyy-MM-dd').format(_selectedDateEndFilter!)),
                        decoration: InputDecoration(
                          labelText: 'Fecha Hasta',
                          border: const OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.calendar_today),
                            onPressed: () => _selectDate(context, (date) {
                              setState(() {
                                _selectedDateEndFilter = date;
                                _fetchExpenses(dateEnd: DateFormat('yyyy-MM-dd').format(date));
                              });
                            }),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<List<Expense>>(
              future: futureExpenses,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No se encontraron egresos.'));
                } else {
                  return ListView.builder(
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      Expense expense = snapshot.data![index];
                      return ListTile(
                        title: Text(expense.description ?? 'Sin descripción'),
                        subtitle: Text('Monto: \u0024${expense.amount.toStringAsFixed(2)} - Fecha: ${expense.date}'),
                        onTap: () async {
                          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => EditExpenseScreen(expense: expense, userId: widget.userId)));
                          if (result == true) {
                            _fetchExpenses(); // Recargar la lista si se modificó/eliminó el egreso
                          }
                        },
                      );
                    },
                  );
                }
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => AddExpenseScreen(userId: widget.userId)));
          if (result == true) {
            _fetchExpenses(); // Recargar la lista si se añadió un egreso
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}