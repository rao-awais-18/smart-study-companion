import 'package:cloud_firestore/cloud_firestore.dart';

class FeedbackModel {
  final String feedbackId;
  final String userId;
  final String userName;
  final String userEmail;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  FeedbackModel({
    required this.feedbackId,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'feedbackId': feedbackId,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'rating': rating,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory FeedbackModel.fromMap(Map<String, dynamic> map, String id) {
    return FeedbackModel(
      feedbackId: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? 'Unknown User',
      userEmail: map['userEmail'] ?? '',
      rating: map['rating']?.toInt() ?? 0,
      comment: map['comment'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
