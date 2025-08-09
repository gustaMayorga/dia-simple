import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/appointment.dart';

class AppointmentService {
  final String baseUrl = "http://127.0.0.1:8001"; // Asegúrate de que esta URL sea correcta

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<int?> _getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  Future<List<Appointment>> getAppointments({String? title, String? description, String? dateStart, String? dateEnd, int? clientId}) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    String url = '$baseUrl/users/$userId/appointments/';
    Map<String, String> queryParams = {};
    if (title != null) {
      queryParams['title'] = title;
    }
    if (description != null) {
      queryParams['description'] = description;
    }
    if (dateStart != null) {
      queryParams['date_start'] = dateStart;
    }
    if (dateEnd != null) {
      queryParams['date_end'] = dateEnd;
    }
    if (clientId != null) {
      queryParams['client_id'] = clientId.toString();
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
      return jsonResponse.map((data) => Appointment.fromJson(data)).toList();
    } else {
      throw Exception('Failed to load appointments');
    }
  }

  Future<Appointment> createAppointment(Appointment appointment) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/users/$userId/appointments/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(appointment.toJson()),
    );

    if (response.statusCode == 201) {
      return Appointment.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create appointment');
    }
  }

  Future<Appointment> updateAppointment(Appointment appointment) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/users/$userId/appointments/${appointment.id}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(appointment.toJson()),
    );

    if (response.statusCode == 200) {
      return Appointment.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to update appointment');
    }
  }

  Future<void> deleteAppointment(int appointmentId) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/users/$userId/appointments/$appointmentId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to delete appointment');
    }
  }

  Future<List<Appointment>> getUpcomingAppointments({int? clientId}) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    String url = '$baseUrl/users/$userId/appointments/?date_before=${DateTime.now().add(Duration(days: 7)).toIso8601String().split('T').first}';
    if (clientId != null) {
      url += '&client_id=$clientId';
    }

    final response = await http.get(
      Uri.parse(url),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => Appointment.fromJson(data)).toList();
    } else {
      throw Exception('Failed to load upcoming appointments');
    }
  }
}
