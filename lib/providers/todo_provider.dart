import 'package:flutter/material.dart';
import '../models/todo_item.dart';

class TodoProvider with ChangeNotifier {
  final List<TodoItem> _items = [];

  List<TodoItem> get items => _items;

  void addTask(String title, {String? audioPath, String? audioFileName}) {
    final newItem = TodoItem(
      id: DateTime.now().toString(),
      title: title,
      hasAudio: audioPath != null,
      audioPath: audioPath,
      audioFileName: audioFileName,
      createdAt: DateTime.now(),
    );
    _items.add(newItem);
    notifyListeners();
  }

  void toggleTask(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      _items[index].isDone = !_items[index].isDone;
      notifyListeners();
    }
  }

  void removeTask(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}
