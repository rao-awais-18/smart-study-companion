import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/recommendation_model.dart';
import '../models/subject_model.dart';
import '../models/task_model.dart';
import '../models/exam_model.dart';
import '../repositories/recommendation_repository.dart';
import '../repositories/subject_repository.dart';
import '../repositories/task_repository.dart';
import '../repositories/exam_repository.dart';

/// ViewModel that combines live Firestore streams from subjects, tasks, and
/// exams with gamification stats to produce dynamic AI recommendations.
///
/// Recommendations refresh automatically whenever any of the underlying
/// data streams emit (subject added/updated, task completed, exam added, etc.)
class RecommendationViewModel extends ChangeNotifier {
  final RecommendationRepository _recRepo = RecommendationRepository();
  final SubjectRepository _subjectRepo = SubjectRepository();
  final TaskRepository _taskRepo = TaskRepository();
  final ExamRepository _examRepo = ExamRepository();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<RecommendationModel> _recommendations = [];
  List<RecommendationModel> get recommendations => _recommendations;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  // Gamification stats (injected from GamificationViewModel)
  int _streak = 0;
  int _xp = 0;
  double _goalPct = 0.0;

  // Latest snapshots from streams
  List<SubjectModel> _subjects = [];
  List<TaskModel> _tasks = [];
  List<ExamModel> _exams = [];

  StreamSubscription? _subjectSub;
  StreamSubscription? _taskSub;
  StreamSubscription? _examSub;

  String? get _userId => _auth.currentUser?.uid;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  /// Call once after login / from initState.
  /// [streak], [xp], [goalPct] come from GamificationViewModel.
  void init({
    required int streak,
    required int xp,
    required double goalPct,
  }) {
    _streak = streak;
    _xp = xp;
    _goalPct = goalPct;

    if (_isInitialized) return;

    final uid = _userId;
    if (uid == null) return;

    _isInitialized = true;

    // Subscribe to all three data streams
    _subjectSub?.cancel();
    _subjectSub = _subjectRepo.getSubjectsStream(uid).listen((subjects) {
      _subjects = subjects;
      _rebuild();
    });

    _taskSub?.cancel();
    _taskSub = _taskRepo.getTasksStream(uid).listen((tasks) {
      _tasks = tasks;
      _rebuild();
    });

    _examSub?.cancel();
    _examSub = _examRepo.getExamsStream(uid).listen((exams) {
      _exams = exams;
      _rebuild();
    });
  }

  /// Update gamification stats and regenerate.
  void updateStats({
    required int streak,
    required int xp,
    required double goalPct,
  }) {
    _streak = streak;
    _xp = xp;
    _goalPct = goalPct;
    _rebuild();
  }

  void _rebuild() {
    _recommendations = _recRepo.generate(
      subjects: _subjects,
      tasks: _tasks,
      exams: _exams,
      currentStreak: _streak,
      xpPoints: _xp,
      goalPercentage: _goalPct,
    );
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _subjectSub?.cancel();
    _taskSub?.cancel();
    _examSub?.cancel();
    super.dispose();
  }
}
