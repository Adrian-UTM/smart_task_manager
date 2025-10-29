import '../../../../core/network/dio_client.dart';
import '../models/task_model.dart';

class TasksRemoteDataSource {
  final DioClient _dioClient;

  TasksRemoteDataSource(this._dioClient);

  // POST: Create a new task
  Future<TaskModel> createTask(TaskModel task) async {
    final response = await _dioClient.post(
      '/posts', // JSONPlaceholder endpoint
      data: {
        "title": task.title,
        "body": task.description,
        "userId": 1,
      },
    );

    return TaskModel.fromJson({
      "id": response.data["id"],
      "title": response.data["title"],
      "description": response.data["body"],
      "completed": task.completed,
    });
  }

  // GET: Fetch task details
  Future<TaskModel> getTaskDetails(int taskId) async {
    final response = await _dioClient.get('/posts/$taskId');

    return TaskModel.fromJson({
      "id": response.data["id"],
      "title": response.data["title"],
      "description": response.data["body"],
      "completed": false,
    });
  }

  // GET: Fetch all tasks
  Future<List<TaskModel>> getAllTasks() async {
    final response = await _dioClient.get('/posts');

    final list = response.data as List;
    return list.map((item) {
      return TaskModel.fromJson({
        "id": item["id"],
        "title": item["title"],
        "description": item["body"],
        "completed": false,
      });
    }).toList();
  }
}
