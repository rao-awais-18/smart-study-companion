import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/exam_model.dart';
import '../repositories/exam_repository.dart';
import '../services/notification_service.dart';

class ExamViewModel extends ChangeNotifier {
  final ExamRepository _repository = ExamRepository();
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

  Stream<List<ExamModel>> get examsStream {
    if (_userId == null) return const Stream.empty();
    return _repository.getExamsStream(_userId!);
  }

  Future<bool> addExam(ExamModel exam) async {
    if (_userId == null) {
      _setError('User not authenticated.');
      return false;
    }
    _setLoading(true);
    _setError(null);
    try {
      await _repository.addExam(_userId!, exam);
      await NotificationService().scheduleExamReminder(exam);
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to add exam: ${e.toString()}');
      return false;
    }
  }

  Future<bool> updateExam(ExamModel exam) async {
    if (_userId == null) {
      _setError('User not authenticated.');
      return false;
    }
    _setLoading(true);
    _setError(null);
    try {
      await _repository.updateExam(_userId!, exam);
      await NotificationService().scheduleExamReminder(exam);
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to update exam: ${e.toString()}');
      return false;
    }
  }

  Future<bool> deleteExam(String examId) async {
    if (_userId == null) {
      _setError('User not authenticated.');
      return false;
    }
    _setLoading(true);
    _setError(null);
    try {
      await _repository.deleteExam(_userId!, examId);
      await NotificationService().cancelExamReminder(examId);
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to delete exam: ${e.toString()}');
      return false;
    }
  }
}
