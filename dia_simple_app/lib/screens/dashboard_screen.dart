import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/finance_service.dart';
import '../services/task_service.dart';
import '../services/appointment_service.dart';
import '../models/income.dart';
import '../models/expense.dart';
import '../models/task.dart';
import '../models/appointment.dart';
import 'add_income_screen.dart';
import 'add_expense_screen.dart';

class DashboardScreen extends StatefulWidget {
  final int userId;
  const DashboardScreen({super.key, required this.userId});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FinanceService _financeService = FinanceService();
  final TaskService _taskService = TaskService();
  final AppointmentService _appointmentService = AppointmentService();

  List<Income> _incomes = [];
  List<Expense> _expenses = [];
  List<Income> _upcomingIncomes = [];
  List<Expense> _upcomingExpenses = [];
  List<Task> _upcomingTasks = [];
  List<Appointment> _upcomingAppointments = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchFinanceData();
  }

  Future<void> _fetchFinanceData() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final incomes = await _financeService.getIncomes();
      final expenses = await _financeService.getExpenses();
      final upcomingIncomes = await _financeService.getUpcomingIncomes();
      final upcomingExpenses = await _financeService.getUpcomingExpenses();
      final upcomingTasks = await _taskService.getUpcomingTasks();
      final upcomingAppointments = await _appointmentService.getUpcomingAppointments();
      setState(() {
        _incomes = incomes;
        _expenses = expenses;
        _upcomingIncomes = upcomingIncomes;
        _upcomingExpenses = upcomingExpenses;
        _upcomingTasks = upcomingTasks;
        _upcomingAppointments = upcomingAppointments;
      });
    } catch (e) {
      setState(() {
        _error = 'Error al cargar datos: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error.isNotEmpty) {
      return Center(child: Text(_error));
    }

    double totalIncome = _incomes.fold(0.0, (sum, item) => sum + item.amount);
    double totalExpense = _expenses.fold(0.0, (sum, item) => sum + item.amount);
    double netProfit = totalIncome - totalExpense;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumen Diario',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            _buildSectionTitle(context, 'Finanzas Hoy'),
            _buildFinanceSummary(totalIncome, totalExpense, netProfit),
            const SizedBox(height: 20),
            _buildFinanceChart(totalIncome, totalExpense),
            const SizedBox(height: 20),
            _buildSectionTitle(context, 'Próximos Ingresos'),
            _buildUpcomingFinanceList(_upcomingIncomes.map((e) => '${e.description ?? 'Ingreso'}: \$${e.amount.toStringAsFixed(2)} (${e.dueDate ?? 'N/A'})').toList()),
            const SizedBox(height: 20),
            _buildSectionTitle(context, 'Próximos Gastos'),
            _buildUpcomingFinanceList(_upcomingExpenses.map((e) => '${e.description ?? 'Gasto'}: \$${e.amount.toStringAsFixed(2)} (${e.dueDate ?? 'N/A'})').toList()),
            const SizedBox(height: 20),
            _buildSectionTitle(context, 'Actividad de Clientes'),
            _buildClientActivity(), // Datos de ejemplo por ahora
            const SizedBox(height: 20),
            _buildSectionTitle(context, 'Próximas Tareas'),
            _buildUpcomingTaskList(_upcomingTasks.map((e) => '${e.title}: ${e.dueDate ?? 'N/A'}').toList()),
            const SizedBox(height: 20),
            _buildSectionTitle(context, 'Próximas Citas'),
            _buildUpcomingAppointmentList(_upcomingAppointments.map((e) => '${e.title}: ${e.date}').toList()),
            const SizedBox(height: 20),
            _buildSectionTitle(context, 'Próximas Actividades'),
            
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            builder: (BuildContext context) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ListTile(
                    leading: const Icon(Icons.add_circle_outline),
                    title: const Text('Añadir Ingreso'),
                    onTap: () async {
                      Navigator.pop(context); // Close the bottom sheet
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddIncomeScreen(userId: widget.userId),
                        ),
                      );
                      _fetchFinanceData(); // Refresh data after returning
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.remove_circle_outline),
                    title: const Text('Añadir Gasto'),
                    onTap: () async {
                      Navigator.pop(context); // Close the bottom sheet
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddExpenseScreen(userId: widget.userId),
                        ),
                      );
                      _fetchFinanceData(); // Refresh data after returning
                    },
                  ),
                ],
              );
            },
          );
        },
        child: const Icon(Icons.add),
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

  Widget _buildFinanceSummary(double income, double expense, double profit) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildFinanceRow('Ingresos:', '\$${income.toStringAsFixed(2)}', Colors.green),
            _buildFinanceRow('Gastos:', '\$${expense.toStringAsFixed(2)}', Colors.red),
            _buildFinanceRow('Ganancia Neta:', '\$${profit.toStringAsFixed(2)}', Colors.blue),
          ],
        ),
      ),
    );
  }

  Widget _buildFinanceRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildFinanceChart(double totalIncome, double totalExpense) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              barGroups: [
                BarChartGroupData(
                  x: 0,
                  barRods: [
                    BarChartRodData(toY: totalIncome, color: Colors.green, width: 20),
                  ],
                ),
                BarChartGroupData(
                  x: 1,
                  barRods: [
                    BarChartRodData(toY: totalExpense, color: Colors.red, width: 20),
                  ],
                ),
              ],
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      switch (value.toInt()) {
                        case 0:
                          return const Text('Ingresos');
                        case 1:
                          return const Text('Gastos');
                        default:
                          return const Text('');
                      }
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: true),
                ),
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(
                show: false,
              ),
              gridData: FlGridData(show: false),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUpcomingFinanceList(List<String> items) {
    if (items.isEmpty) {
      return const Text('No hay elementos próximos.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Text(item, style: const TextStyle(fontSize: 16)),
      )).toList(),
    );
  }

  Widget _buildClientActivity() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildActivityRow('Nuevos Clientes:', '2'),
            _buildActivityRow('Clientes Activos:', '58'),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildUpcomingTaskList(List<String> items) {
    if (items.isEmpty) {
      return const Text('No hay tareas próximas.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Text(item, style: const TextStyle(fontSize: 16)),
      )).toList(),
    );
  }

  Widget _buildUpcomingAppointmentList(List<String> items) {
    if (items.isEmpty) {
      return const Text('No hay citas próximas.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Text(item, style: const TextStyle(fontSize: 16)),
      )).toList(),
    );
  }

  Widget _buildActivityItem(String title, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          const Icon(Icons.event, color: Colors.blue),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(time, style: const TextStyle(fontSize: 14, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
