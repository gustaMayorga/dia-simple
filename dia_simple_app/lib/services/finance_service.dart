import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/income.dart';
import '../models/expense.dart';

class FinanceService {
  final String baseUrl = "http://127.0.0.1:8001"; // Asegúrate de que esta URL sea correcta

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<int?> _getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  Future<List<Income>> getIncomes({String? description, String? status, String? dateStart, String? dateEnd, int? clientId}) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    String url = '$baseUrl/users/$userId/incomes/';
    Map<String, String> queryParams = {};
    if (description != null) {
      queryParams['description'] = description;
    }
    if (status != null) {
      queryParams['status'] = status;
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
      return jsonResponse.map((data) => Income.fromJson(data)).toList();
    } else {
      throw Exception('Failed to load incomes');
    }
  }

  Future<List<Expense>> getExpenses({String? description, String? status, String? dateStart, String? dateEnd, int? clientId}) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    String url = '$baseUrl/users/$userId/expenses/';
    Map<String, String> queryParams = {};
    if (description != null) {
      queryParams['description'] = description;
    }
    if (status != null) {
      queryParams['status'] = status;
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
      return jsonResponse.map((data) => Expense.fromJson(data)).toList();
    } else {
      throw Exception('Failed to load expenses');
    }
  }

  Future<Income> createIncome(Income income) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/users/$userId/incomes/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(income.toJson()),
    );

    if (response.statusCode == 201) {
      return Income.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create income');
    }
  }

  Future<Expense> createExpense(Expense expense) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/users/$userId/expenses/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(expense.toJson()),
    );

    if (response.statusCode == 201) {
      return Expense.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create expense');
    }
  }

  Future<Income> updateIncome(Income income) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/users/$userId/incomes/${income.id}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(income.toJson()),
    );

    if (response.statusCode == 200) {
      return Income.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to update income');
    }
  }

  Future<void> deleteIncome(int incomeId) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/users/$userId/incomes/$incomeId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to delete income');
    }
  }

  Future<Expense> updateExpense(Expense expense) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/users/$userId/expenses/${expense.id}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(expense.toJson()),
    );

    if (response.statusCode == 200) {
      return Expense.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to update expense');
    }
  }

  Future<void> deleteExpense(int expenseId) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/users/$userId/expenses/$expenseId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to delete expense');
    }
  }

  Future<List<Income>> getIncomesByStatus(String status) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/users/$userId/incomes/?status=$status'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => Income.fromJson(data)).toList();
    } else {
      throw Exception('Failed to load incomes by status');
    }
  }

  Future<List<Expense>> getExpensesByStatus(String status) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/users/$userId/expenses/?status=$status'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => Expense.fromJson(data)).toList();
    } else {
      throw Exception('Failed to load expenses by status');
    }
  }

  Future<Income> getIncome(int incomeId) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/users/$userId/incomes/$incomeId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return Income.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load income');
    }
  }

  Future<Expense> getExpense(int expenseId) async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/users/$userId/expenses/$expenseId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return Expense.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load expense');
    }
  }

  Future<List<Income>> getUpcomingIncomes() async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/users/$userId/incomes/?status=pending&due_date_before=${DateTime.now().add(Duration(days: 7)).toIso8601String().split('T').first}'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => Income.fromJson(data)).toList();
    } else {
      throw Exception('Failed to load upcoming incomes');
    }
  }

  Future<List<Expense>> getUpcomingExpenses() async {
    final token = await _getToken();
    final userId = await _getUserId();
    if (token == null || userId == null) {
      throw Exception('Token o User ID no encontrados');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/users/$userId/expenses/?status=pending&due_date_before=${DateTime.now().add(Duration(days: 7)).toIso8601String().split('T').first}'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => Expense.fromJson(data)).toList();
    } else {
      throw Exception('Failed to load upcoming expenses');
    }
  }
}
