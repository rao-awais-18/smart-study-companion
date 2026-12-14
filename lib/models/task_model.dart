import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final bool isCompleted;
  final int xpReward;

  /// Anti-cheat gate: once XP is awarded for this task it is permanently true.
  /// Uncompleting the task does NOT reset this flag.
  final bool isXpAwarded;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    this.isCompleted = false,
    this.xpReward = 15, // always 15 – fixed server-side, never editable in UI
    this.isXpAwarded = false,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
    int? xpReward,
    bool? isXpAwarded,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      xpReward: xpReward ?? this.xpReward,
      isXpAwarded: isXpAwarded ?? this.isXpAwarded,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'dueDate': Timestamp.fromDate(dueDate),
      'isCompleted': isCompleted,
      'xpReward': xpReward,
      'isXpAwarded': isXpAwarded,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map, String documentId) {
    return TaskModel(
      id: documentId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      dueDate: (map['dueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isCompleted: map['isCompleted'] ?? false,
      xpReward: (map['xpReward'] ?? 15) as int,
      isXpAwarded: map['isXpAwarded'] ?? false,
    );
  }
}
