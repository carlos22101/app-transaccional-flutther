import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/task_model.dart';

class TaskRemoteDataSource {
  final http.Client client;
  final SharedPreferences prefs;

  TaskRemoteDataSource(this.client, this.prefs);

  String get _token => prefs.getString(AppConstants.tokenKey) ?? '';
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $_token',
  };

  Future<List<TaskModel>> getTasks() async {
    final response = await client.get(
      Uri.parse('${AppConstants.baseUrl}/tasks'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body);
      return list.map((e) => TaskModel.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Error al cargar tareas');
  }

  Future<TaskModel> createTask(String title, String description) async {
    final response = await client.post(
      Uri.parse('${AppConstants.baseUrl}/tasks'),
      headers: _headers,
      body: jsonEncode({'title': title, 'description': description}),
    );
    if (response.statusCode == 201) {
      return TaskModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al crear tarea');
  }

  Future<TaskModel> updateTask(int id, Map<String, dynamic> data) async {
    final response = await client.put(
      Uri.parse('${AppConstants.baseUrl}/tasks/$id'),
      headers: _headers,
      body: jsonEncode(data),
    );
    if (response.statusCode == 200) {
      return TaskModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar tarea');
  }

  Future<void> deleteTask(int id) async {
    final response = await client.delete(
      Uri.parse('${AppConstants.baseUrl}/tasks/$id'),
      headers: _headers,
    );
    if (response.statusCode != 200) {
      throw Exception('Error al eliminar tarea');
    }
  }
}
