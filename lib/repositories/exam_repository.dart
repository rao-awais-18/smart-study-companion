import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/exam_model.dart';

class ExamRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference _col(String userId) {
    return _firestore.collection('users').doc(userId).collection('exams');
  }

  Future<void> addExam(String userId, ExamModel exam) async {
    await _col(userId).add(exam.toMap());
  }

  Future<void> updateExam(String userId, ExamModel exam) async {
    await _col(userId).doc(exam.id).update(exam.toMap());
  }

  Future<void> deleteExam(String userId, String examId) async {
    await _col(userId).doc(examId).delete();
  }

  Stream<List<ExamModel>> getExamsStream(String userId) {
    return _col(userId)
        .orderBy('examDate', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ExamModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  /// One-time fetch for schedule generation.
  Future<List<ExamModel>> getExams(String userId) async {
    final snap = await _col(userId).get();
    return snap.docs.map((doc) {
      return ExamModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }).toList();
  }
}
