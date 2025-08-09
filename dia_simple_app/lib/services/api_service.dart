import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/client_model.dart';
import '../models/client_create_model.dart';
import '../models/income_model.dart';
import '../models/income_create_model.dart';
import '../models/expense_model.dart';
import '../models/expense_create_model.dart';
import '../models/quotation_model.dart';
import '../models/quotation_create_model.dart';
import '../models/task_model.dart';
import '../models/task_create_model.dart';
import '../models/category_model.dart';
import '../models/token_model.dart';
import '../models/user_model.dart';
import '../models/user_create_model.dart';
import '../models/role_model.dart';
import '../models/appointment_model.dart';
import '../models/appointment_create_model.dart';

class ApiService {
  static const String _baseUrl = 'http://localhost:8001'; // URL para el navegador web (localhost) o tu IP local si usas un dispositivo físico

  Future<String?> _getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  // --- Autenticación y Usuarios ---
  Future<Token> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/token'),
      headers: <String, String>{
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'username': email,
        'password': password,
      },
    );

    if (response.statusCode == 200) {
      return Token.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to login');
    }
  }

  Future<User> registerUser(UserCreate user) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/users/'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 201) {
      return User.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to register user');
    }
  }

  Future<List<Role>> getRoles() async {
    final response = await http.get(Uri.parse('$_baseUrl/roles/'));

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
      List<Role> roles = body.map((dynamic item) => Role.fromJson(item)).toList();
      return roles;
    } else {
      throw Exception('Failed to load roles');
    }
  }

  // --- Clientes ---
  Future<List<Client>> getClients() async {
    final response = await http.get(Uri.parse('$_baseUrl/clients/'));

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
      List<Client> clients = body.map((dynamic item) => Client.fromJson(item)).toList();
      return clients;
    } else {
      throw Exception('Failed to load clients');
    }
  }

  Future<Client> createClient(ClientCreate client) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/clients/'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(client.toJson()),
    );

    if (response.statusCode == 201) {
      return Client.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to create client');
    }
  }

  Future<Client> updateClient(int clientId, ClientCreate client) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/clients/$clientId'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(client.toJson()),
    );

    if (response.statusCode == 200) {
      return Client.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to update client');
    }
  }

  Future<void> deleteClient(int clientId) async {
    final response = await http.delete(Uri.parse('$_baseUrl/clients/$clientId'));

    if (response.statusCode != 204) { // 204 No Content es el código esperado para una eliminación exitosa
      throw Exception('Failed to delete client');
    }
  }

  // --- Ingresos ---
  Future<List<Income>> getIncomes() async {
    final token = await _getAccessToken();
    final response = await http.get(Uri.parse('$_baseUrl/incomes/'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
      List<Income> incomes = body.map((dynamic item) => Income.fromJson(item)).toList();
      return incomes;
    } else {
      throw Exception('Failed to load incomes');
    }
  }

  Future<Income> createIncome(IncomeCreate income) async {
    final token = await _getAccessToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/incomes/'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(income.toJson()),
    );

    if (response.statusCode == 201) {
      return Income.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to create income');
    }
  }

  Future<Income> updateIncome(int incomeId, IncomeCreate income) async {
    final token = await _getAccessToken();
    final response = await http.put(
      Uri.parse('$_baseUrl/incomes/$incomeId'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(income.toJson()),
    );

    if (response.statusCode == 200) {
      return Income.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to update income');
    }
  }

  Future<void> deleteIncome(int incomeId) async {
    final token = await _getAccessToken();
    final response = await http.delete(Uri.parse('$_baseUrl/incomes/$incomeId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 204) { // 204 No Content es el código esperado para una eliminación exitosa
      throw Exception('Failed to delete income');
    }
  }

  // --- Egresos ---
  Future<List<Expense>> getExpenses() async {
    final token = await _getAccessToken();
    final response = await http.get(Uri.parse('$_baseUrl/expenses/'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
      List<Expense> expenses = body.map((dynamic item) => Expense.fromJson(item)).toList();
      return expenses;
    } else {
      throw Exception('Failed to load expenses');
    }
  }

  Future<Expense> createExpense(ExpenseCreate expense) async {
    final token = await _getAccessToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/expenses/'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(expense.toJson()),
    );

    if (response.statusCode == 201) {
      return Expense.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to create expense');
    }
  }

  Future<Expense> updateExpense(int expenseId, ExpenseCreate expense) async {
    final token = await _getAccessToken();
    final response = await http.put(
      Uri.parse('$_baseUrl/expenses/$expenseId'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(expense.toJson()),
    );

    if (response.statusCode == 200) {
      return Expense.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to update expense');
    }
  }

  Future<void> deleteExpense(int expenseId) async {
    final token = await _getAccessToken();
    final response = await http.delete(Uri.parse('$_baseUrl/expenses/$expenseId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 204) { // 204 No Content es el código esperado para una eliminación exitosa
      throw Exception('Failed to delete expense');
    }
  }

  // --- Cotizaciones ---
  Future<List<Quotation>> getQuotations() async {
    final token = await _getAccessToken();
    final response = await http.get(Uri.parse('$_baseUrl/quotations/'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
      List<Quotation> quotations = body.map((dynamic item) => Quotation.fromJson(item)).toList();
      return quotations;
    } else {
      throw Exception('Failed to load quotations');
    }
  }

  Future<Quotation> createQuotation(QuotationCreate quotation) async {
    final token = await _getAccessToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/quotations/'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(quotation.toJson()),
    );

    if (response.statusCode == 201) {
      return Quotation.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to create quotation');
    }
  }

  Future<Quotation> updateQuotation(int quotationId, String status) async {
    final token = await _getAccessToken();
    final response = await http.put(
      Uri.parse('$_baseUrl/quotations/$quotationId?status=$status'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return Quotation.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to update quotation');
    }
  }

  Future<void> deleteQuotation(int quotationId) async {
    final token = await _getAccessToken();
    final response = await http.delete(Uri.parse('$_baseUrl/quotations/$quotationId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 204) { // 204 No Content es el código esperado para una eliminación exitosa
      throw Exception('Failed to delete quotation');
    }
  }

  // --- Tareas ---
  Future<List<Task>> getTasks() async {
    final token = await _getAccessToken();
    final response = await http.get(Uri.parse('$_baseUrl/tasks/'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
      List<Task> tasks = body.map((dynamic item) => Task.fromJson(item)).toList();
      return tasks;
    } else {
      throw Exception('Failed to load tasks');
    }
  }

  Future<Task> createTask(TaskCreate task) async {
    final token = await _getAccessToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/tasks/'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode == 201) {
      return Task.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to create task');
    }
  }

  Future<Task> updateTask(int taskId, TaskCreate task) async {
    final token = await _getAccessToken();
    final response = await http.put(
      Uri.parse('$_baseUrl/tasks/$taskId'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode == 200) {
      return Task.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to update task');
    }
  }

  Future<void> deleteTask(int taskId) async {
    final token = await _getAccessToken();
    final response = await http.delete(Uri.parse('$_baseUrl/tasks/$taskId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 204) { // 204 No Content es el código esperado para una eliminación exitosa
      throw Exception('Failed to delete task');
    }
  }

  // --- Categorías ---
  Future<List<Category>> getCategories() async {
    final token = await _getAccessToken();
    final response = await http.get(Uri.parse('$_baseUrl/categories/'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
      List<Category> categories = body.map((dynamic item) => Category.fromJson(item)).toList();
      return categories;
    } else {
      throw Exception('Failed to load categories');
    }
  }

  Future<Category> createCategory(Category category) async {
    final token = await _getAccessToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/categories/'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(category.toJson()),
    );

    if (response.statusCode == 201) {
      return Category.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to create category');
    }
  }

  Future<Category> updateCategory(int categoryId, Category category) async {
    final token = await _getAccessToken();
    final response = await http.put(
      Uri.parse('$_baseUrl/categories/$categoryId'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(category.toJson()),
    );

    if (response.statusCode == 200) {
      return Category.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to update category');
    }
  }

  Future<void> deleteCategory(int categoryId) async {
    final token = await _getAccessToken();
    final response = await http.delete(Uri.parse('$_baseUrl/categories/$categoryId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 204) { // 204 No Content es el código esperado para una eliminación exitosa
      throw Exception('Failed to delete category');
    }
  }

  // --- Appointments ---
  Future<List<Appointment>> getAppointments(int userId) async {
    final token = await _getAccessToken();
    final response = await http.get(Uri.parse('$_baseUrl/users/$userId/appointments/'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
      List<Appointment> appointments = body.map((dynamic item) => Appointment.fromJson(item)).toList();
      return appointments;
    } else {
      throw Exception('Failed to load appointments');
    }
  }

  Future<Appointment> createAppointment(int userId, AppointmentCreateModel appointment) async {
    final token = await _getAccessToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/users/$userId/appointments/'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(appointment.toJson()),
    );

    if (response.statusCode == 200) { // Should be 201 for creation, but the backend returns 200
      return Appointment.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to create appointment');
    }
  }
}