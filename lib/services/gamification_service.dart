import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_study_companion/models/user_model.dart';

/// XP award amounts — single source of truth.
class XpReward {
  static const int dailyLogin = 5;
  static const int subjectAdded = 10;
  static const int taskCompleted = 15;
}

class GamificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ──────────────────────────────────────────────────────────────────────────
  //  Internal helper: write only gamification fields (merge: true)
  // ──────────────────────────────────────────────────────────────────────────
  Future<void> _patchUser(String uid, Map<String, dynamic> data) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .set(data, SetOptions(merge: true));
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  Daily login: award XP + update streak
  // ──────────────────────────────────────────────────────────────────────────
  /// Call this once per app session after the user is confirmed logged-in.
  /// Returns the updated [UserModel].
  Future<UserModel> processDailyLogin(UserModel user) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final lastActive = user.lastActiveDate != null
        ? DateTime(user.lastActiveDate!.year, user.lastActiveDate!.month,
            user.lastActiveDate!.day)
        : null;

    // Already processed today — no change.
    if (lastActive != null && lastActive == today) {
      return user;
    }

    int newXp = user.xpPoints + XpReward.dailyLogin;
    int newStreak = user.currentStreak;
    int newHighest = user.highestStreak;

    if (lastActive == null) {
      // First login ever
      newStreak = 1;
    } else {
      final diff = today.difference(lastActive).inDays;
      if (diff == 1) {
        // Active yesterday → continue streak
        newStreak += 1;
      } else {
        // Missed one or more days → reset
        newStreak = 1;
      }
    }

    if (newStreak > newHighest) newHighest = newStreak;

    final updated = user.copyWith(
      xpPoints: newXp,
      currentStreak: newStreak,
      highestStreak: newHighest,
      lastActiveDate: now,
    );

    await _patchUser(user.uid, {
      'xpPoints': updated.xpPoints,
      'currentStreak': updated.currentStreak,
      'highestStreak': updated.highestStreak,
      'lastActiveDate': updated.lastActiveDate!.toIso8601String(),
    });

    return updated;
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  Award XP for a specific action
  // ──────────────────────────────────────────────────────────────────────────
  Future<UserModel> awardXp(UserModel user, int amount) async {
    final newXp = user.xpPoints + amount;
    final updated = user.copyWith(xpPoints: newXp);
    await _patchUser(user.uid, {'xpPoints': newXp});
    return updated;
  }

  /// Fetch a raw Firestore document map for [userId].
  /// Used by GamificationViewModel to read the server-side XP after an
  /// atomic batch write (e.g. task completion).
  Future<Map<String, dynamic>?> getUserDoc(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    return doc.exists ? doc.data() : null;
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  Recalculate goal percentage from subjects subcollection
  // ──────────────────────────────────────────────────────────────────────────
  /// Goal = avg( currentScore / targetScore ) across all subjects.
  /// If targetScore == 0 for a subject, that subject is skipped.
  Future<UserModel> recalculateGoal(UserModel user) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('subjects')
        .get();

    double total = 0;
    int count = 0;

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final double current = (data['currentScore'] ?? 0.0).toDouble();
      final double target = (data['targetScore'] ?? 0.0).toDouble();
      if (target > 0) {
        total += (current / target).clamp(0.0, 1.0);
        count++;
      }
    }

    final double percentage = count > 0 ? (total / count) * 100 : 0.0;
    final updated = user.copyWith(goalPercentage: percentage);

    await _patchUser(user.uid, {'goalPercentage': percentage});
    return updated;
  }
}
