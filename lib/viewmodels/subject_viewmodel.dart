import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/subject_model.dart';
import '../repositories/subject_repository.dart';

class SubjectViewModel extends ChangeNotifier {
  final SubjectRepository _repository = SubjectRepository();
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

  Stream<List<SubjectModel>> get subjectsStream {
    if (_userId == null) {
      return const Stream.empty();
    }
    return _repository.getSubjectsStream(_userId!);
  }

  Future<bool> addSubject(SubjectModel subject) async {
    if (_userId == null) {
      _setError('User not authenticated.');
      return false;
    }
    _setLoading(true);
    _setError(null);
    try {
      await _repository.addSubject(_userId!, subject);
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to add subject: ${e.toString()}');
      return false;
    }
  }

  Future<bool> updateSubject(SubjectModel subject) async {
    if (_userId == null) {
      _setError('User not authenticated.');
      return false;
    }
    _setLoading(true);
    _setError(null);
    try {
      await _repository.updateSubject(_userId!, subject);
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to update subject: ${e.toString()}');
      return false;
    }
  }

  Future<bool> deleteSubject(String subjectId) async {
    if (_userId == null) {
      _setError('User not authenticated.');
      return false;
    }
    _setLoading(true);
    _setError(null);
    try {
      await _repository.deleteSubject(_userId!, subjectId);
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to delete subject: ${e.toString()}');
      return false;
    }
  }
}
