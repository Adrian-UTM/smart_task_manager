import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_task_manager/features/tasks/data/datasources/task_local_datasource.dart';
import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';

/// Provider for the local data source
final taskLocalDataSourceProvider = Provider<TaskLocalDataSource>((ref) {
  return TaskLocalDataSource();
});

/// Notifier to handle task creation, loading, and toggling
class TasksNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  TasksNotifier(this._localDataSource) : super(const AsyncValue.loading()) {
    loadAllTasks(); // Load tasks when the notifier is created
  }

  final TaskLocalDataSource _localDataSource;

  Future<void> loadAllTasks() async {
    print('TasksNotifier: Loading all tasks...');
    try {
      final tasks = await _localDataSource.loadTasks();
      state = AsyncValue.data(tasks);
      print('TasksNotifier: Loaded tasks. State: ${state.value}');
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      print('TasksNotifier: Error loading tasks: $e');
    }
  }

  Future<void> createTask(String title, String description) async {
    print('TasksNotifier: Creating task with title: $title');
    try {
      final newTask = Task(
        id: DateTime.now().millisecondsSinceEpoch,
        title: title,
        description: description,
        completed: false,
      );
      print('TasksNotifier: New task created: $newTask');

      final currentTasks = [...(state.value ?? <Task>[])];
      print('TasksNotifier: Current tasks before adding: $currentTasks');
      currentTasks.add(newTask);

      await _localDataSource.saveTasks(currentTasks); // Save tasks after creation
      state = AsyncValue.data(currentTasks);
      print('TasksNotifier: Task created and saved. State: ${state.value}');
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      print('TasksNotifier: Error creating task: $e');
    }
  }

  void toggleTask(int id) {
    print('TasksNotifier: Toggling task with ID: $id');
    final currentTasks = [...(state.value ?? <Task>[])];
    final index = currentTasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      final updated = currentTasks[index].copyWith(
        completed: !currentTasks[index].completed,
      );
      print('TasksNotifier: Task updated: $updated');
      currentTasks[index] = updated;
      _localDataSource.saveTasks(currentTasks); // Save tasks after toggling
      state = AsyncValue.data(currentTasks);
      print('TasksNotifier: Task toggled and saved. State: ${state.value}');
    } else {
      print('TasksNotifier: Task with ID $id not found.');
    }
  }

  Future<void> updateTask(Task updatedTask) async {
    print('TasksNotifier: Updating task with ID: ${updatedTask.id}');
    final currentTasks = [...(state.value ?? <Task>[])];
    final index = currentTasks.indexWhere((task) => task.id == updatedTask.id);
    if (index != -1) {
      currentTasks[index] = updatedTask;
      await _localDataSource.saveTasks(currentTasks); // Save tasks after updating
      state = AsyncValue.data(currentTasks);
      print('TasksNotifier: Task updated and saved. State: ${state.value}');
    } else {
      print('TasksNotifier: Task with ID ${updatedTask.id} not found for update.');
    }
  }

  void deleteTask(int id) {
    print('TasksNotifier: Deleting task with ID: $id');
    final currentTasks = [...(state.value ?? <Task>[])];
    currentTasks.removeWhere((task) => task.id == id);
    _localDataSource.saveTasks(currentTasks);
    state = AsyncValue.data(currentTasks);
    print('TasksNotifier: Task deleted. State: ${state.value}');
  }
}


/// Global provider for the UI
final tasksProvider =
    StateNotifierProvider<TasksNotifier, AsyncValue<List<Task>>>((ref) {
  final localDataSource = ref.watch(taskLocalDataSourceProvider);
  return TasksNotifier(localDataSource);
});

/// Provider to hold the search query
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Provider to filter tasks based on the search query
final filteredTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final searchQuery = ref.watch(searchQueryProvider);
  final tasksAsyncValue = ref.watch(tasksProvider);

  return tasksAsyncValue.when(
    data: (tasks) {
      if (searchQuery.isEmpty) {
        return AsyncValue.data(tasks);
      }
      final filteredTasks = tasks.where((task) {
        final titleMatches = task.title.toLowerCase().contains(searchQuery.toLowerCase());
        final descriptionMatches = task.description.toLowerCase().contains(searchQuery.toLowerCase());
        return titleMatches || descriptionMatches;
      }).toList();
      return AsyncValue.data(filteredTasks);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stackTrace) => AsyncValue.error(error, stackTrace),
  );
});
