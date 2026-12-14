import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/feedback_model.dart';
import '../repositories/feedback_repository.dart';

class FeedbackViewModel extends ChangeNotifier {
  final FeedbackRepository _repository = FeedbackRepository();
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  String? _error;
  String? get error => _error;

  List<FeedbackModel> _userFeedbacks = [];
  List<FeedbackModel> get userFeedbacks => _userFeedbacks;

  List<FeedbackModel> _allFeedbacks = [];
  List<FeedbackModel> get allFeedbacks => _allFeedbacks;

  StreamSubscription<List<FeedbackModel>>? _feedbacksSubscription;

  Future<bool> submitFeedback({
    required String userId,
    required String userName,
    required String userEmail,
    required int rating,
    String? comment,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      if (rating < 1 || rating > 5) {
        throw Exception('Please select a valid rating between 1 and 5.');
      }

      // Spam check: prevent identical feedback within 5 minutes
      if (_userFeedbacks.isNotEmpty) {
        final lastFeedback = _userFeedbacks.first;
        final now = DateTime.now();
        final diff = now.difference(lastFeedback.createdAt);

        if (diff.inMinutes < 5 &&
            lastFeedback.rating == rating &&
            lastFeedback.comment == comment) {
          throw Exception('You cannot submit identical feedback within 5 minutes.');
        }
      }

      final feedbackId = const Uuid().v4();
      final newFeedback = FeedbackModel(
        feedbackId: feedbackId,
        userId: userId,
        userName: userName,
        userEmail: userEmail,
        rating: rating,
        comment: comment?.trim().isEmpty ?? true ? null : comment!.trim(),
        createdAt: DateTime.now(),
      );

      await _repository.addFeedback(newFeedback);
      
      // Add to local user feedbacks immediately so it updates without a fetch
      _userFeedbacks.insert(0, newFeedback);
      
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  Future<void> fetchUserFeedbacks(String userId) async {
    _setLoading(true);
    _error = null;
    try {
      _userFeedbacks = await _repository.getUserFeedbacks(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void initAdminFeedbacksStream() {
    _error = null;
    _feedbacksSubscription?.cancel();
    _feedbacksSubscription = _repository.getFeedbacksStream().listen(
      (feedbacks) {
        _allFeedbacks = feedbacks;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  double get averageRating {
    if (_allFeedbacks.isEmpty) return 0.0;
    double total = _allFeedbacks.fold(0, (sum, item) => sum + item.rating);
    return total / _allFeedbacks.length;
  }

  int get totalFeedbacks => _allFeedbacks.length;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _feedbacksSubscription?.cancel();
    super.dispose();
  }
}
