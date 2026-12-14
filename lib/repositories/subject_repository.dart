import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/subject_model.dart';

class SubjectRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference _getUserSubjectsCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('subjects');
  }

  Future<void> addSubject(String userId, SubjectModel subject) async {
    await _getUserSubjectsCollection(userId).add(subject.toMap());
  }

  Future<void> updateSubject(String userId, SubjectModel subject) async {
    await _getUserSubjectsCollection(userId).doc(subject.id).update(subject.toMap());
  }

  Future<void> deleteSubject(String userId, String subjectId) async {
    await _getUserSubjectsCollection(userId).doc(subjectId).delete();
  }

  Stream<List<SubjectModel>> getSubjectsStream(String userId) {
    return _getUserSubjectsCollection(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return SubjectModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }
}
