import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../models/enums.dart';
import '../services/database_service.dart';

class TaskProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  List<TaskModel> _tasks = [];

  List<TaskModel> get tasks => List.unmodifiable(_tasks);

  void updateTasksFromStream(List<TaskModel> newTasks) {
    _tasks = newTasks;
    notifyListeners();
  }

  Future<void> acceptTask(String taskId, String agentId) async {
    await _db.acceptTask(taskId, agentId);
  }

  Future<void> completeTask(String taskId) async {
    await _db.completeTask(taskId);
  }

  Future<void> updateTaskStatus(String taskId, TaskStatus status, {
    String? selfieUrl,
    double? latitude,
    double? longitude,
    String? intent,
    String? objection,
  }) async {
    await _db.updateTaskStatus(
      taskId, 
      status, 
      selfieUrl: selfieUrl,
      lat: latitude,
      lng: longitude,
      intent: intent,
      objection: objection,
    );
  }

  Future<void> skipTask(String taskId) async {
    await _db.skipTask(taskId);
  }

  // Admin Methods
  Future<void> addNewTask(TaskModel task) async {
    await _db.addTask(task);
  }

  Future<void> updateExistingTask(TaskModel task) async {
    await _db.updateTask(task);
  }

  Future<void> removeTask(String taskId) async {
    await _db.deleteTask(taskId);
  }
}
