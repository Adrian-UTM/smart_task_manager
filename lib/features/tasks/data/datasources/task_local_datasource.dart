import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';

class TaskLocalDataSource {
  static const _tasksKey = 'tasks';

  Future<List<Task>> loadTasks() async {
    print('TaskLocalDataSource: Loading tasks...');
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = prefs.getStringList(_tasksKey);
    if (tasksJson == null) {
      print('TaskLocalDataSource: No tasks found locally.');
      return [];
    }
    final tasks = tasksJson.map((jsonString) => Task.fromJson(json.decode(jsonString) as Map<String, dynamic>)).toList();
    print('TaskLocalDataSource: Loaded ${tasks.length} tasks: $tasks');
    return tasks;
  }

  Future<void> saveTasks(List<Task> tasks) async {
    print('TaskLocalDataSource: Saving ${tasks.length} tasks: $tasks');
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = tasks.map((task) => json.encode(task.toJson())).toList();
    print('TaskLocalDataSource: Saving JSON: $tasksJson');
    await prefs.setStringList(_tasksKey, tasksJson);
    print('TaskLocalDataSource: Tasks saved successfully.');
  }
}
