import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class TaskRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference _col(String userId) {
    return _firestore.collection('users').doc(userId).collection('tasks');
  }

  CollectionReference _xpHistory(String userId) {
    return _firestore.collection('users').doc(userId).collection('xpHistory');
  }

  Future<void> addTask(String userId, TaskModel task) async {
    await _col(userId).add(task.toMap());
  }

  Future<void> updateTask(String userId, TaskModel task) async {
    await _col(userId).doc(task.id).update(task.toMap());
  }

  Future<void> deleteTask(String userId, String taskId) async {
    await _col(userId).doc(taskId).delete();
  }

  /// Marks a task complete / incomplete.
  ///
  /// Anti-cheat rules enforced here (repository layer, not UI):
  /// - XP is awarded at most ONCE per task lifetime (isXpAwarded gate).
  /// - Uncompleting never removes already-awarded XP.
  /// - All decisions are based on the Firestore field [isXpAwarded], not on
  ///   the in-memory object, so they survive restarts.
  ///
  /// Returns true if XP was awarded on this call.
  Future<bool> toggleComplete(String userId, TaskModel task) async {
    final bool becomingComplete = !task.isCompleted;

    if (becomingComplete && !task.isXpAwarded) {
      // ── First-ever completion: award XP + lock the gate ──────────────────
      final batch = _firestore.batch();

      // 1. Update task document
      batch.update(_col(userId).doc(task.id), {
        'isCompleted': true,
        'isXpAwarded': true, // permanent – never reset
      });

      // 2. Increment XP on user document (atomic)
      batch.update(
        _firestore.collection('users').doc(userId),
        {'xpPoints': FieldValue.increment(task.xpReward)},
      );

      // 3. Write XP transaction history
      batch.set(_xpHistory(userId).doc(), {
        'taskId': task.id,
        'taskName': task.title,
        'xpEarned': task.xpReward,
        'awardedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
      return true; // XP was awarded
    } else {
      // ── No XP change: just flip isCompleted ──────────────────────────────
      await _col(userId).doc(task.id).update({
        'isCompleted': becomingComplete,
        // isXpAwarded is intentionally NOT touched here
      });
      return false; // no XP awarded
    }
  }

  Stream<List<TaskModel>> getTasksStream(String userId) {
    return _col(userId)
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return TaskModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  /// One-time fetch for goal calculation.
  Future<List<TaskModel>> getTasks(String userId) async {
    final snap = await _col(userId).get();
    return snap.docs.map((doc) {
      return TaskModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }).toList();
  }
}
