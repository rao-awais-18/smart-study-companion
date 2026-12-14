import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../repositories/task_repository.dart';
import '../services/notification_service.dart';
import 'gamification_viewmodel.dart';

class TaskViewModel extends ChangeNotifier {
  final TaskRepository _repository = TaskRepository();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String? get _userId => _auth.currentUser?.uid;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Stream<List<TaskModel>> get tasksStream {
    if (_userId == null) return const Stream.empty();
    return _repository.getTasksStream(_userId!);
  }

  Future<bool> addTask(TaskModel task) async {
    if (_userId == null) {
      _setError('User not authenticated.');
      return false;
    }
    _setLoading(true);
    _setError(null);
    try {
      // Enforce fixed xpReward = 15, ignore anything the UI might pass
      final safeTask = task.copyWith(xpReward: 15, isXpAwarded: false);
      await _repository.addTask(_userId!, safeTask);
      await NotificationService().scheduleTaskReminder(safeTask);
      return true;
    } catch (e) {
      _setError('Failed to add task: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateTask(TaskModel task) async {
    if (_userId == null) {
      _setError('User not authenticated.');
      return false;
    }
    _setLoading(true);
    _setError(null);
    try {
      // Keep the existing isXpAwarded value so editing never resets the gate
      final safeTask = task.copyWith(xpReward: 15);
      await _repository.updateTask(_userId!, safeTask);
      await NotificationService().scheduleTaskReminder(safeTask);
      return true;
    } catch (e) {
      _setError('Failed to update task: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteTask(String taskId) async {
    if (_userId == null) {
      _setError('User not authenticated.');
      return false;
    }
    _setLoading(true);
    _setError(null);
    try {
      await _repository.deleteTask(_userId!, taskId);
      await NotificationService().cancelTaskReminder(taskId);
      return true;
    } catch (e) {
      _setError('Failed to delete task: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Toggles task completion.
  ///
  /// If this is the task's first-ever completion, the repository awards XP
  /// atomically and we refresh [GamificationViewModel] so the UI stays in sync.
  /// Subsequent completions / uncompletion never touch XP.
  ///
  /// [context] is required only to locate [GamificationViewModel] via Provider.
  Future<bool> toggleComplete(TaskModel task, BuildContext context) async {
    if (_userId == null) return false;
    // Capture Provider reference before any await (lint: use_build_context_synchronously)
    GamificationViewModel? gamVm;
    try {
      gamVm = Provider.of<GamificationViewModel>(context, listen: false);
    } catch (_) {}
    try {
      final xpAwarded = await _repository.toggleComplete(_userId!, task);

      if (xpAwarded && gamVm != null) {
        await gamVm.syncXpFromFirestore(_userId!);
      }

      // Notification management
      if (!task.isCompleted) {
        // Becoming complete
        await NotificationService().cancelTaskReminder(task.id);
      } else {
        // Becoming incomplete again
        final updatedTask = task.copyWith(isCompleted: false);
        await NotificationService().scheduleTaskReminder(updatedTask);
      }

      return true;
    } catch (e) {
      _setError('Failed to update task: ${e.toString()}');
      return false;
    }
  }
}
