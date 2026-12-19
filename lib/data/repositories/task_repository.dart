import 'package:flutter/foundation.dart';

import '../../domain/models/task.dart';
import '../services/campus_service.dart';

class TaskRepository extends ChangeNotifier {
  TaskRepository(this._campusService);

  final CampusService _campusService;
  List<Task> _tasks = [];
  bool _hasLoaded = false;
  Future<void>? _loading;

  List<Task> get tasks => List.unmodifiable(_tasks);

  int get pendingCount => _tasks.where((task) => !task.isCompleted).length;

  int get completedCount => _tasks.where((task) => task.isCompleted).length;

  Future<void> load({bool forceRefresh = false}) {
    if (_hasLoaded && !forceRefresh) return Future<void>.value();
    if (_loading != null && !forceRefresh) return _loading!;

    final request = _fetchTasks();
    _loading = request;
    return request.whenComplete(() {
      if (identical(_loading, request)) _loading = null;
    });
  }

  Future<void> _fetchTasks() async {
    final response = await _campusService.fetchTasks();
    _tasks = response.map(Task.fromJson).toList(growable: true);
    _hasLoaded = true;
    notifyListeners();
  }

  void toggleTask(String taskId) {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index == -1) return;

    final task = _tasks[index];
    _tasks[index] = task.copyWith(isCompleted: !task.isCompleted);
    notifyListeners();
  }
}
