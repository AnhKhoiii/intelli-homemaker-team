import 'package:flutter/foundation.dart';
import '../data/task_repository.dart';
import '../domain/task_assignee.dart';
import '../domain/task_draft.dart';
import '../domain/task_item.dart';

class TasksController extends ChangeNotifier {
  TasksController({required this.repository});

  final TaskRepository repository;

  bool _isLoading = false;
  bool _disposed = false;
  String? _errorMessage;
  TaskScope _selectedScope = TaskScope.personal;
  List<TaskItem> _tasks = [];
  List<TaskAssignee> _assignees = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  TaskScope get selectedScope => _selectedScope;
  List<TaskItem> get tasks => List.unmodifiable(_tasks);
  List<TaskAssignee> get assignees => List.unmodifiable(_assignees);

  List<TaskItem> get toBuyTasks => _tasks.where((t) => !t.isDone).toList();
  List<TaskItem> get doneTasks => _tasks.where((t) => t.isDone).toList();

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _assignees = await repository.getAssignees();
      _tasks = await repository.getTasks(_selectedScope);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Không thể tải danh sách công việc: $e';
      _tasks = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() => load();

  Future<void> refreshAssignees() async {
    try {
      final latest = await repository.getAssignees();
      if (_disposed) return;
      _assignees = latest;
      notifyListeners();
    } catch (_) {
      // Giữ danh sách hiện có nếu làm mới nền thất bại.
    }
  }

  Future<void> setScope(TaskScope scope) async {
    if (_selectedScope == scope && _tasks.isNotEmpty) {
      if (scope == TaskScope.family) {
        await refreshAssignees();
      }
      return;
    }
    _selectedScope = scope;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_selectedScope == TaskScope.family) {
        _assignees = await repository.getAssignees();
      }
      _tasks = await repository.getTasks(_selectedScope);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Không thể chuyển danh mục công việc: $e';
    } finally {
      _isLoading = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<TaskItem> addTask(TaskDraft draft) async {
    draft.validate();
    try {
      final created = await repository.addTask(draft);
      if (created.scope == _selectedScope) {
        _tasks = [created, ..._tasks];
        notifyListeners();
      }
      return created;
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<TaskItem> updateTask(
    TaskItem task, {
    bool updateDescription = false,
  }) async {
    try {
      final updated = await repository.updateTask(
        task,
        updateDescription: updateDescription,
      );
      final index = _tasks.indexWhere((t) => t.id == updated.id);
      if (index != -1) {
        final list = List<TaskItem>.from(_tasks);
        if (updated.scope == _selectedScope) {
          list[index] = updated;
        } else {
          list.removeAt(index);
        }
        _tasks = list;
        notifyListeners();
      }
      return updated;
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleTask(String taskId) async {
    final target = _tasks.firstWhere((t) => t.id == taskId);
    try {
      final updated = await repository.setTaskDone(taskId, !target.isDone);
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index != -1) {
        final list = List<TaskItem>.from(_tasks);
        list[index] = updated;
        _tasks = list;
        notifyListeners();
      }
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await repository.deleteTask(taskId);
      _tasks = _tasks.where((t) => t.id != taskId).toList();
      notifyListeners();
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
