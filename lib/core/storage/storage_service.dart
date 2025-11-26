import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static const String _authBoxName = 'auth';
  static const String _tasksBoxName = 'tasks';
  
  static late Box _authBox;
  static late Box _tasksBox;
  
  static Future<void> init() async {
    _authBox = await Hive.openBox(_authBoxName);
    _tasksBox = await Hive.openBox(_tasksBoxName);
  }
  
  // Auth methods
  static bool get isLoggedIn => _authBox.get('isLoggedIn', defaultValue: false);
  
  static Future<void> setLoggedIn(bool value) async {
    await _authBox.put('isLoggedIn', value);
  }
  
  // Tasks methods
  static Box get tasksBox => _tasksBox;
}

