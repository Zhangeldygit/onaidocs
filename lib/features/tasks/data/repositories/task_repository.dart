import '../../../../core/storage/storage_service.dart';
import '../models/task_model.dart';

class TaskRepository {
  Future<List<TaskModel>> getAllTasks() async {
    final box = StorageService.tasksBox;
    final tasks = <TaskModel>[];

    for (var key in box.keys) {
      final task = box.get(key) as TaskModel?;
      if (task != null) {
        tasks.add(task);
      }
    }

    return tasks..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<TaskModel?> getTaskById(String id) async {
    final box = StorageService.tasksBox;
    return box.get(id) as TaskModel?;
  }

  Future<void> saveTask(TaskModel task) async {
    final box = StorageService.tasksBox;
    await box.put(task.id, task);
  }

  Future<void> deleteTask(String id) async {
    final box = StorageService.tasksBox;
    await box.delete(id);
  }

  Future<List<TaskModel>> searchTasks(String query) async {
    final allTasks = await getAllTasks();
    final lowerQuery = query.toLowerCase();

    return allTasks.where((task) {
      return task.title.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}
