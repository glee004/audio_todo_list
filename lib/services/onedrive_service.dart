import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import '../models/todo_item.dart';

class OneDriveService {
  final AuthService _authService = AuthService();

  Future<String?> _getToken() => _authService.getAccessToken();

  Future<List<TodoItem>> loadTasks() async {
    final token = await _getToken();
    if (token == null) {
      debugPrint('No access token');
      return [];
    }

    try {
      // Try to get existing file
      final url = Uri.parse('https://graph.microsoft.com/v1.0/me/drive/special/approot:/todo_list.json:/content');
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((e) => TodoItem.fromJson(e)).toList();
      } else if (response.statusCode == 404) {
        // File doesn't exist yet
        return [];
      } else {
        debugPrint('Failed to load tasks: ${response.statusCode} ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('Error loading tasks: $e');
      return [];
    }
  }

  Future<void> saveTasks(List<TodoItem> tasks) async {
    final token = await _getToken();
    if (token == null) return;

    try {
      final content = jsonEncode(tasks.map((e) => e.toJson()).toList());
      final url = Uri.parse('https://graph.microsoft.com/v1.0/me/drive/special/approot:/todo_list.json:/content');

      final response = await http.put(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: content,
      );
      
      if (response.statusCode != 201 && response.statusCode != 200) {
         debugPrint('Failed to save tasks: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      debugPrint('Error saving tasks: $e');
    }
  }
}
