import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/task_service.dart';
import '../models/task.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late Future<List<Task>> futureTasks;
  final TaskService _taskService = TaskService();
  final TextEditingController _searchController = TextEditingController();
  String? _selectedStatusFilter;
  DateTime? _selectedDueDateStartFilter;
  DateTime? _selectedDueDateEndFilter;
  bool _isLoading = false;

  final List<String> _statusOptions = ['all', 'pending', 'completed'];

  @override
  void initState() {
    super.initState();
    _fetchTasks();
  }

  void _fetchTasks({
    String? title,
    String? description,
    bool? isCompleted,
    String? dueDateStart,
    String? dueDateEnd,
  }) {
    setState(() {
      _isLoading = true;
    });
    _taskService.getTasks(
      title: title,
      description: description,
      isCompleted: isCompleted,
      dueDateStart: dueDateStart,
      dueDateEnd: dueDateEnd,
    ).then((tasks) {
      setState(() {
        futureTasks = Future.value(tasks);
        _isLoading = false;
      });
    }).catchError((error) {
      setState(() {
        _isLoading = false;
        print('Error al cargar tareas: $error');
      });
    });
  }

  void _onSearchChanged(String text) {
    _fetchTasks(title: text, description: text); // Busca por título o descripción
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
        title: const Text('Tareas'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight * 2.5), // Ajusta la altura
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar tareas por título o descripción...',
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
                        _fetchTasks();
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
                            child: Text(status == 'all' ? 'Todos' : (status == 'pending' ? 'Pendiente' : 'Completada')),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedStatusFilter = newValue;
                            _fetchTasks(
                              isCompleted: newValue == 'all' ? null : (newValue == 'completed'),
                            );
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: TextFormField(
                        readOnly: true,
                        controller: TextEditingController(text: _selectedDueDateStartFilter == null ? '' : DateFormat('yyyy-MM-dd').format(_selectedDueDateStartFilter!)),
                        decoration: InputDecoration(
                          labelText: 'Fecha Venc. Desde',
                          border: const OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.calendar_today),
                            onPressed: () => _selectDate(context, (date) {
                              setState(() {
                                _selectedDueDateStartFilter = date;
                                _fetchTasks(dueDateStart: DateFormat('yyyy-MM-dd').format(date));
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
                        controller: TextEditingController(text: _selectedDueDateEndFilter == null ? '' : DateFormat('yyyy-MM-dd').format(_selectedDueDateEndFilter!)),
                        decoration: InputDecoration(
                          labelText: 'Fecha Venc. Hasta',
                          border: const OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.calendar_today),
                            onPressed: () => _selectDate(context, (date) {
                              setState(() {
                                _selectedDueDateEndFilter = date;
                                _fetchTasks(dueDateEnd: DateFormat('yyyy-MM-dd').format(date));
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
          : FutureBuilder<List<Task>>(
              future: futureTasks,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No se encontraron tareas.'));
                } else {
                  return ListView.builder(
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      Task task = snapshot.data![index];
                      return ListTile(
                        title: Text(task.title),
                        subtitle: Text('${task.description} - Vence: ${task.dueDate} - Completada: ${task.isCompleted ? 'Sí' : 'No'}'),
                        onTap: () async {
                          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => EditTaskScreen(task: task)));
                          if (result == true) {
                            _fetchTasks(); // Recargar la lista si se modificó la tarea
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
          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddTaskScreen()));
          if (result == true) {
            _fetchTasks(); // Recargar la lista si se añadió una tarea
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
