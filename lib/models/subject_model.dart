import 'package:cloud_firestore/cloud_firestore.dart';

class SubjectModel {
  final String id;
  final String subjectName;
  final String teacherName;
  final double currentScore;
  final double targetScore;
  final DateTime createdAt;

  SubjectModel({
    required this.id,
    required this.subjectName,
    required this.teacherName,
    required this.currentScore,
    required this.targetScore,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'subjectName': subjectName,
      'teacherName': teacherName,
      'currentScore': currentScore,
      'targetScore': targetScore,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory SubjectModel.fromMap(Map<String, dynamic> map, String documentId) {
    return SubjectModel(
      id: documentId,
      subjectName: map['subjectName'] ?? '',
      teacherName: map['teacherName'] ?? '',
      currentScore: (map['currentScore'] ?? 0.0).toDouble(),
      targetScore: (map['targetScore'] ?? 0.0).toDouble(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
