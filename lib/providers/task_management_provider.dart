import 'package:flutter/material.dart';
import 'package:flutter_ui_class/models/card_data_model.dart';
import 'package:flutter_ui_class/repositories/task_repository.dart';

class TaskManagementProvider with ChangeNotifier {
  final TaskRepository _repository = TaskRepository();

  List<CardDataModel> tasks = [];

  /// Get the repository instance
  TaskRepository get repository => _repository;

  /// Get tasks stream for real-time updates
  Stream<TaskStreamData> getTasksStream() {
    return _repository.getTasksStream();
  }

  /// Add a task to Firestore
  Future<void> addTask(CardDataModel task) async {
    try {
      await _repository.addTask(task);
      notifyListeners();
    } catch (e) {
      print('Error in provider adding task: $e');
      rethrow;
    }
  }

  /// Delete a task from Firestore
  Future<void> deleteTask(String taskId) async {
    try {
      await _repository.deleteTask(taskId);
      notifyListeners();
    } catch (e) {
      print('Error in provider deleting task: $e');
      rethrow;
    }
  }

  /// Add a task to local list (for backward compatibility)
  void addTaskExternal(CardDataModel task) {
    tasks.add(task);
    notifyListeners();
  }

  void printTaskCount() {
    print("Total tasks: ${tasks.length}");
  }

  void addTaskAuto() {
    tasks.add(
      CardDataModel(
        title: "Task ${tasks.length + 1}",
        description: "This is task ${tasks.length + 1}",
        phoneNumber: '',
        password: '',
      ),
    );

    print("Added Task ${tasks.length}");
    print(tasks.last);
    notifyListeners();
  }
}
