import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app/app.dart';
import 'core/storage/storage_service.dart';
import 'features/tasks/data/models/task_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register adapters
  Hive.registerAdapter(TaskModelAdapter());
  Hive.registerAdapter(TaskPriorityAdapter());

  // Initialize storage
  await StorageService.init();

  runApp(const OnaidocsApp());
}
