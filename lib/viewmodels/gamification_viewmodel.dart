import 'package:flutter/material.dart';
import 'package:smart_study_companion/models/user_model.dart';
import 'package:smart_study_companion/services/gamification_service.dart';

class GamificationViewModel extends ChangeNotifier {
  final GamificationService _service = GamificationService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // ── Expose live stats from currentUser ────────────────────────────────────
  UserModel? _user;

  int get xpPoints => _user?.xpPoints ?? 0;
  int get currentStreak => _user?.currentStreak ?? 0;
  int get highestStreak => _user?.highestStreak ?? 0;
  double get goalPercentage => _user?.goalPercentage ?? 0.0;

  // ──────────────────────────────────────────────────────────────────────────
  //  Called from AuthViewModel after login resolves to a known user.
  // ──────────────────────────────────────────────────────────────────────────
  Future<void> onUserLoaded(UserModel user) async {
    _user = user;
    notifyListeners();

    // Run daily-login processing (idempotent for the same calendar day)
    _isLoading = true;
    notifyListeners();
    try {
      _user = await _service.processDailyLogin(user);
      await _refreshGoal();
    } catch (_) {
      // Silent fail — gamification is non-critical
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  Award XP for specific actions
  // ──────────────────────────────────────────────────────────────────────────
  Future<void> awardSubjectAdded() async {
    if (_user == null) return;
    try {
      _user = await _service.awardXp(_user!, XpReward.subjectAdded);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> awardTaskCompleted() async {
    if (_user == null) return;
    try {
      _user = await _service.awardXp(_user!, XpReward.taskCompleted);
      notifyListeners();
    } catch (_) {}
  }

  /// Pull the current XP value directly from Firestore and update local state.
  /// Called after [TaskRepository.toggleComplete] awards XP atomically so
  /// the UI counter stays perfectly in sync without a double-increment.
  Future<void> syncXpFromFirestore(String userId) async {
    if (_user == null) return;
    try {
      final doc = await _service.getUserDoc(userId);
      if (doc != null) {
        _user = _user!.copyWith(xpPoints: doc['xpPoints'] ?? _user!.xpPoints);
        notifyListeners();
      }
    } catch (_) {}
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  Goal recalculation (call after any subject create/update)
  // ──────────────────────────────────────────────────────────────────────────
  Future<void> _refreshGoal() async {
    if (_user == null) return;
    _user = await _service.recalculateGoal(_user!);
    notifyListeners();
  }

  Future<void> refreshGoal() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _refreshGoal();
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  /// Call when user logs out to clear state.
  void reset() {
    _user = null;
    notifyListeners();
  }
}
