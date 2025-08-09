import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/alert.dart';

class AlertService {
  final String baseUrl = "http://127.0.0.1:8001"; // Asegúrate de que esta URL sea correcta

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<int?> _getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  Future<List<Alert>> getAlerts() async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Token no encontrado');
    }

    final userId = await _getUserId();
    if (userId == null) {
      throw Exception('User ID no encontrado');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/alerts?user_id=$userId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => Alert.fromJson(data)).toList();
    } else {
      throw Exception('Failed to load alerts');
    }
  }
}
