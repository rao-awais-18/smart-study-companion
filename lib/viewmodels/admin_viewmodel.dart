import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/subject_model.dart';
import '../models/task_model.dart';
import '../models/exam_model.dart';
import '../repositories/admin_repository.dart';

class AdminViewModel extends ChangeNotifier {
  final AdminRepository _repository = AdminRepository();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  List<UserModel> _users = [];
  List<UserModel> get users => _users;

  Map<String, String> _userIdToName = {};

  Stream<List<AdminSubjectWrapper>> get subjectsStream {
    return _repository.getSubjectsStream().map((list) {
      final mapped = list.map((item) {
        final subject = SubjectModel.fromMap(item['data'], item['id']);
        final userName = _userIdToName[item['uid']] ?? 'Unknown User';
        return AdminSubjectWrapper(subject, userName);
      }).toList();
      mapped.sort((a, b) => b.subject.createdAt.compareTo(a.subject.createdAt));
      return mapped;
    });
  }

  Stream<List<AdminTaskWrapper>> get tasksStream {
    return _repository.getTasksStream().map((list) {
      final mapped = list.map((item) {
        final task = TaskModel.fromMap(item['data'], item['id']);
        final userName = _userIdToName[item['uid']] ?? 'Unknown User';
        return AdminTaskWrapper(task, userName);
      }).toList();
      mapped.sort((a, b) => a.task.dueDate.compareTo(b.task.dueDate));
      return mapped;
    });
  }

  Stream<List<AdminExamWrapper>> get examsStream {
    return _repository.getExamsStream().map((list) {
      final mapped = list.map((item) {
        final exam = ExamModel.fromMap(item['data'], item['id']);
        final userName = _userIdToName[item['uid']] ?? 'Unknown User';
        return AdminExamWrapper(exam, userName);
      }).toList();
      mapped.sort((a, b) => a.exam.examDate.compareTo(b.exam.examDate));
      return mapped;
    });
  }

  int _totalUsersCount = 0;
  int get totalUsersCount => _totalUsersCount;

  int _totalSubjectsCount = 0;
  int get totalSubjectsCount => _totalSubjectsCount;

  int _totalTasksCount = 0;
  int get totalTasksCount => _totalTasksCount;

  int _totalExamsCount = 0;
  int get totalExamsCount => _totalExamsCount;

  int _totalXP = 0;
  int get totalXP => _totalXP;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  Future<void> fetchDashboardStats() async {
    _setLoading(true);
    _setError(null);
    try {
      _totalUsersCount = await _repository.getUsersCount();
      _totalSubjectsCount = await _repository.getSubjectsCount();
      _totalTasksCount = await _repository.getTasksCount();
      _totalExamsCount = await _repository.getExamsCount();
      _totalXP = await _repository.getTotalXP();
      _users = await _repository.getAllUsers();
      _userIdToName = { for (var u in _users) u.uid: u.fullName };
    } catch (e) {
      _setError('Failed to fetch dashboard stats: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> fetchUsers() async {
    _setLoading(true);
    _setError(null);
    try {
      _users = await _repository.getAllUsers();
      _userIdToName = { for (var u in _users) u.uid: u.fullName };
    } catch (e) {
      _setError('Failed to fetch users: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Deprecated Future fetches
  Future<void> fetchSubjects() async {}
  Future<void> fetchTasks() async {}
  Future<void> fetchExams() async {}

  Future<void> changeUserRole(String uid, String newRole) async {
    try {
      await _repository.updateUserRole(uid, newRole);
      final index = _users.indexWhere((u) => u.uid == uid);
      if (index != -1) {
        _users[index] = _users[index].copyWith(role: newRole);
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to change user role: $e');
    }
  }

  Future<void> deleteUser(String uid) async {
    try {
      await _repository.deleteUser(uid);
      _users.removeWhere((u) => u.uid == uid);
      _totalUsersCount--;
      notifyListeners();
    } catch (e) {
      _setError('Failed to delete user: $e');
    }
  }
}

class AdminSubjectWrapper {
  final SubjectModel subject;
  final String userName;
  AdminSubjectWrapper(this.subject, this.userName);
}

class AdminTaskWrapper {
  final TaskModel task;
  final String userName;
  AdminTaskWrapper(this.task, this.userName);
}

class AdminExamWrapper {
  final ExamModel exam;
  final String userName;
  AdminExamWrapper(this.exam, this.userName);
}
