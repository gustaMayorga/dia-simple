import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/client.dart';
import '../models/client_create_model.dart';
import '../models/appointment.dart';
import '../models/task.dart';
import '../models/income.dart';
import '../models/client_history.dart';
import '../models/expense.dart';
import '../services/appointment_service.dart';
import '../services/task_service.dart';
import '../services/finance_service.dart';

class ClientService {
  final String baseUrl = "http://127.0.0.1:8001"; // Asegúrate de que esta URL sea correcta

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<int?> _getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  Future<List<Client>> getClients({String? name, String? email, String? phone, String? notes, DateTime? lastContactDate, double? totalRevenue}) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Token no encontrado');
    }

    String url = '$baseUrl/clients/';
    Map<String, String> queryParams = {};
    if (name != null) {
      queryParams['name'] = name;
    }
    if (email != null) {
      queryParams['email'] = email;
    }
    if (phone != null) {
      queryParams['phone'] = phone;
    }
    if (notes != null) {
      queryParams['notes'] = notes;
    }
    if (lastContactDate != null) {
      queryParams['last_contact_date'] = lastContactDate.toIso8601String().split('T').first;
    }
    if (totalRevenue != null) {
      queryParams['total_revenue'] = totalRevenue.toString();
    }

    if (queryParams.isNotEmpty) {
      url += '?' + Uri.encodeQueryComponent(queryParams.entries.map((e) => '${e.key}=${e.value}').join('&'));
    }

    final response = await http.get(
      Uri.parse(url),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => Client.fromJson(data)).toList();
    } else {
      throw Exception('Failed to load clients');
    }
  }

  Future<Client> createClient(ClientCreate client) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Token no encontrado');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/clients/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(client.toJson()),
    );

    if (response.statusCode == 201) {
      return Client.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create client');
    }
  }

  Future<Client> updateClient(int clientId, ClientCreate client) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Token no encontrado');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/clients/$clientId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(client.toJson()),
    );

    if (response.statusCode == 200) {
      return Client.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to update client');
    }
  }

  Future<void> deleteClient(int clientId) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Token no encontrado');
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/clients/$clientId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to delete client');
    }
  }

  Future<List<Appointment>> getClientAppointments(int clientId) async {
    final AppointmentService appointmentService = AppointmentService();
    return await appointmentService.getAppointments(clientId: clientId);
  }

  Future<List<Task>> getClientTasks(int clientId) async {
    final TaskService taskService = TaskService();
    return await taskService.getTasks(clientId: clientId);
  }

  Future<List<Income>> getClientIncomes(int clientId) async {
    final FinanceService financeService = FinanceService();
    return await financeService.getIncomes(clientId: clientId);
  }

  Future<List<Expense>> getClientExpenses(int clientId) async {
    final FinanceService financeService = FinanceService();
    return await financeService.getExpenses(clientId: clientId);
  }

  Future<ClientHistory> getClientHistory(int clientId) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Token no encontrado');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/clients/$clientId/history'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return ClientHistory.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load client history');
    }
  }
}
