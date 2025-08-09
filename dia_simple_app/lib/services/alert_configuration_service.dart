import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/alert_configuration.dart';

class AlertConfigurationService {
  final String baseUrl = "http://127.0.0.1:8001"; // Asegúrate de que esta URL sea correcta

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<int?> _getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  Future<AlertConfiguration> createAlertConfiguration(AlertConfigurationCreate config) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Token no encontrado');
    }

    final userId = await _getUserId();
    if (userId == null) {
      throw Exception('User ID no encontrado');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/users/$userId/alert_configurations/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(config.toJson()),
    );

    if (response.statusCode == 201) {
      return AlertConfiguration.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create alert configuration');
    }
  }

  Future<List<AlertConfiguration>> getAlertConfigurations() async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Token no encontrado');
    }

    final userId = await _getUserId();
    if (userId == null) {
      throw Exception('User ID no encontrado');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/users/$userId/alert_configurations/'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => AlertConfiguration.fromJson(data)).toList();
    } else {
      throw Exception('Failed to load alert configurations');
    }
  }

  Future<AlertConfiguration> getAlertConfiguration(int configId) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Token no encontrado');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/alert_configurations/$configId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return AlertConfiguration.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load alert configuration');
    }
  }

  Future<AlertConfiguration> updateAlertConfiguration(int configId, AlertConfigurationCreate config) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Token no encontrado');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/alert_configurations/$configId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(config.toJson()),
    );

    if (response.statusCode == 200) {
      return AlertConfiguration.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to update alert configuration');
    }
  }

  Future<void> deleteAlertConfiguration(int configId) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Token no encontrado');
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/alert_configurations/$configId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to delete alert configuration');
    }
  }
}
