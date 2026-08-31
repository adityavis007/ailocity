import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../models/enums.dart';

class TaskProvider with ChangeNotifier {
  final List<TaskModel> _tasks = [];

  List<TaskModel> get tasks => List.unmodifiable(_tasks);

  void setTasks(List<TaskModel> tasks) {
    _tasks.clear();
    _tasks.addAll(tasks);
    notifyListeners();
  }

  // Task State Machine logic
  void updateTaskStatus(String taskId, TaskStatus newStatus, {
    String? agentId, 
    String? selfieUrl,
    double? latitude,
    double? longitude,
    String? intent,
    String? objection,
  }) {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index == -1) return;

    final currentTask = _tasks[index];
    
    // ... validation logic omitted for brevity in replace call, but keeping it ...
    // Wait, I should replace the whole method body to be safe since I'm adding fields to copyWith.
    
    bool isValidTransition = false;
    switch (currentTask.status) {
      case TaskStatus.available:
        if (newStatus == TaskStatus.accepted) isValidTransition = true;
        break;
      case TaskStatus.accepted:
        if (newStatus == TaskStatus.submitted) isValidTransition = true;
        break;
      case TaskStatus.submitted:
        if (newStatus == TaskStatus.approved || newStatus == TaskStatus.rejected) isValidTransition = true;
        break;
      case TaskStatus.approved:
      case TaskStatus.rejected:
        isValidTransition = false;
        break;
    }

    if (isValidTransition) {
      _tasks[index] = currentTask.copyWith(
        status: newStatus,
        assignedAgentId: agentId ?? currentTask.assignedAgentId,
        selfieUrl: selfieUrl ?? currentTask.selfieUrl,
        latitude: latitude ?? currentTask.latitude,
        longitude: longitude ?? currentTask.longitude,
        customerIntent: intent ?? currentTask.customerIntent,
        objections: objection ?? currentTask.objections,
      );
      notifyListeners();
    }
  }
}
