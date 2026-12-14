import 'package:cloud_firestore/cloud_firestore.dart';

class ExamModel {
  final String id;
  final String subject;
  final DateTime examDate;
  final double targetScore;

  const ExamModel({
    required this.id,
    required this.subject,
    required this.examDate,
    required this.targetScore,
  });

  /// Days remaining until exam (0 if today or past).
  int get daysRemaining {
    final today = DateTime(
        DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final exam = DateTime(examDate.year, examDate.month, examDate.day);
    final diff = exam.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  bool get isPast => daysRemaining == 0 && DateTime.now().isAfter(examDate);

  ExamModel copyWith({
    String? id,
    String? subject,
    DateTime? examDate,
    double? targetScore,
  }) {
    return ExamModel(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      examDate: examDate ?? this.examDate,
      targetScore: targetScore ?? this.targetScore,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'subject': subject,
      'examDate': Timestamp.fromDate(examDate),
      'targetScore': targetScore,
    };
  }

  factory ExamModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ExamModel(
      id: documentId,
      subject: map['subject'] ?? '',
      examDate: (map['examDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      targetScore: (map['targetScore'] ?? 0.0).toDouble(),
    );
  }
}
