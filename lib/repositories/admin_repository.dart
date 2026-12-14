import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/subject_model.dart';
import '../models/task_model.dart';
import '../models/exam_model.dart';
import 'dart:async';

class AdminRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<UserModel>> getAllUsers() async {
    final snapshot = await _firestore.collection('users').orderBy('createdAt', descending: true).get();
    return snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
  }

  Future<void> updateUserRole(String uid, String newRole) async {
    await _firestore.collection('users').doc(uid).update({'role': newRole});
  }

  Future<void> deleteUser(String uid) async {
    await _firestore.collection('users').doc(uid).delete();
  }

  Future<int> getUsersCount() async {
    final snapshot = await _firestore.collection('users').count().get();
    return snapshot.count ?? 0;
  }

  Future<int> getSubjectsCount() async {
    final users = await getAllUsers();
    int total = 0;
    for (var user in users) {
      final snapshot = await _firestore.collection('users').doc(user.uid).collection('subjects').count().get();
      total += snapshot.count ?? 0;
    }
    return total;
  }

  Future<int> getTasksCount() async {
    final users = await getAllUsers();
    int total = 0;
    for (var user in users) {
      final snapshot = await _firestore.collection('users').doc(user.uid).collection('tasks').count().get();
      total += snapshot.count ?? 0;
    }
    return total;
  }

  Future<int> getExamsCount() async {
    final users = await getAllUsers();
    int total = 0;
    for (var user in users) {
      final snapshot = await _firestore.collection('users').doc(user.uid).collection('exams').count().get();
      total += snapshot.count ?? 0;
    }
    return total;
  }

  Future<int> getTotalXP() async {
    final snapshot = await _firestore.collection('users').get();
    int total = 0;
    for (var doc in snapshot.docs) {
      final data = doc.data();
      total += (data['xpPoints'] ?? 0) as int;
    }
    return total;
  }



  Stream<List<Map<String, dynamic>>> _getCombinedSubcollectionStream(String subcollectionName) {
    StreamController<List<Map<String, dynamic>>> controller = StreamController.broadcast();
    Map<String, List<Map<String, dynamic>>> allData = {};
    Map<String, StreamSubscription> subscriptions = {};
    StreamSubscription? usersSubscription;

    void emit() {
      if (controller.isClosed) return;
      List<Map<String, dynamic>> combined = [];
      for (var dataList in allData.values) {
        combined.addAll(dataList);
      }
      controller.add(combined);
    }

    usersSubscription = _firestore.collection('users').snapshots().listen((usersSnapshot) {
      Set<String> currentUserIds = {};
      for (var userDoc in usersSnapshot.docs) {
        final uid = userDoc.id;
        currentUserIds.add(uid);
        
        if (!subscriptions.containsKey(uid)) {
          subscriptions[uid] = _firestore.collection('users').doc(uid).collection(subcollectionName)
              .snapshots()
              .listen((querySnapshot) {
            allData[uid] = querySnapshot.docs.map((doc) => {
              'id': doc.id,
              'uid': uid,
              'data': doc.data()
            }).toList();
            emit();
          });
        }
      }

      final removedUids = subscriptions.keys.where((uid) => !currentUserIds.contains(uid)).toList();
      for (var uid in removedUids) {
        subscriptions[uid]?.cancel();
        subscriptions.remove(uid);
        allData.remove(uid);
      }
      emit();
    }, onError: (e) {
      if (!controller.isClosed) controller.addError(e);
    });

    controller.onCancel = () {
      usersSubscription?.cancel();
      for (var sub in subscriptions.values) {
        sub.cancel();
      }
    };

    return controller.stream;
  }

  Stream<List<Map<String, dynamic>>> getSubjectsStream() {
    return _getCombinedSubcollectionStream('subjects');
  }

  Stream<List<Map<String, dynamic>>> getTasksStream() {
    return _getCombinedSubcollectionStream('tasks');
  }

  Stream<List<Map<String, dynamic>>> getExamsStream() {
    return _getCombinedSubcollectionStream('exams');
  }
}
