import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/feedback_model.dart';

class FeedbackRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionPath = 'feedbacks';

  Future<void> addFeedback(FeedbackModel feedback) async {
    await _firestore
        .collection(_collectionPath)
        .doc(feedback.feedbackId)
        .set(feedback.toMap());
  }

  Future<List<FeedbackModel>> getUserFeedbacks(String userId) async {
    final querySnapshot = await _firestore
        .collection(_collectionPath)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => FeedbackModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Stream<List<FeedbackModel>> getFeedbacksStream() {
    return _firestore
        .collection(_collectionPath)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FeedbackModel.fromMap(doc.data(), doc.id))
            .toList());
  }
}
