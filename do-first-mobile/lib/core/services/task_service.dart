import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../models/task.dart';
import 'session_service.dart';

class TaskService {

  static const String baseUrl =
      "http://localhost:3000/api/v1/tasks";

static Future<List<Task>> getTasks() async {

  final token = await SessionService.getToken();

  final response = await http.get(
    Uri.parse("$baseUrl?completed=false"), // ✅ FILTER TASK AKTIF
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json"
    },
  );

  if (response.statusCode != 200) {
    throw Exception("Failed load tasks");
  }

  final List data = jsonDecode(response.body);

  return data.map((e) => Task.fromJson(e)).toList();
}

  static Future<void> createTask({
    required String title,
    required int importance,
    required int difficulty,
    required int urgency,
    required String deadline,
  }) async {

    final token = await SessionService.getToken();

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "title": title,
        "importance": importance,
        "difficulty": difficulty,
        "urgency": urgency,
        "deadline": deadline,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception("Create task failed");
    }
  }
}