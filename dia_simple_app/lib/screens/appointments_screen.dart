import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/appointment_service.dart';
import '../models/appointment.dart';
import 'add_appointment_screen.dart';
import 'edit_appointment_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  final int userId;

  const AppointmentsScreen({Key? key, required this.userId}) : super(key: key);

  @override
  _AppointmentsScreenState createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  late Future<List<Appointment>> futureAppointments;
  final AppointmentService _appointmentService = AppointmentService();
  final TextEditingController _searchController = TextEditingController();
  DateTime? _selectedDateStartFilter;
  DateTime? _selectedDateEndFilter;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  void _fetchAppointments({
    String? title,
    String? description,
    String? dateStart,
    String? dateEnd,
  }) {
    setState(() {
      _isLoading = true;
    });
    _appointmentService.getAppointments(
      title: title,
      description: description,
      dateStart: dateStart,
      dateEnd: dateEnd,
    ).then((appointments) {
      setState(() {
        futureAppointments = Future.value(appointments);
        _isLoading = false;
      });
    }).catchError((error) {
      setState(() {
        _isLoading = false;
        print('Error al cargar citas: $error');
      });
    });
  }

  void _onSearchChanged(String text) {
    _fetchAppointments(title: text, description: text); // Busca por título o descripción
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
        title: const Text('Mis Citas'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight * 2.5), // Ajusta la altura
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar citas por título o descripción...',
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
                        _fetchAppointments();
                      },
                    ),
                  ),
                  onChanged: _onSearchChanged,
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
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
                                _fetchAppointments(dateStart: DateFormat('yyyy-MM-dd').format(date));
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
                                _fetchAppointments(dateEnd: DateFormat('yyyy-MM-dd').format(date));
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
          : FutureBuilder<List<Appointment>>(
              future: futureAppointments,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No se encontraron citas.'));
                } else {
                  return ListView.builder(
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      Appointment appointment = snapshot.data![index];
                      return ListTile(
                        title: Text(appointment.title),
                        subtitle: Text('${appointment.date} - ${appointment.description ?? ''}'),
                        onTap: () async {
                          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => EditAppointmentScreen(appointment: appointment)));
                          if (result == true) {
                            _fetchAppointments(); // Recargar la lista si se modificó la cita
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
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddAppointmentScreen(userId: widget.userId)),
          );
          if (result == true) {
            _fetchAppointments(); // Recargar la lista si se añadió una cita
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
