import 'package:flutter/material.dart';

enum RecommendationPriority { high, medium, low }

class RecommendationModel {
  final String title;
  final String detail;
  final RecommendationPriority priority;
  final String duration;
  final IconData icon;

  const RecommendationModel({
    required this.title,
    required this.detail,
    required this.priority,
    required this.duration,
    required this.icon,
  });

  String get priorityLabel {
    switch (priority) {
      case RecommendationPriority.high:
        return 'high';
      case RecommendationPriority.medium:
        return 'medium';
      case RecommendationPriority.low:
        return 'low';
    }
  }

  Color get priorityColor {
    switch (priority) {
      case RecommendationPriority.high:
        return Colors.redAccent;
      case RecommendationPriority.medium:
        return Colors.amber;
      case RecommendationPriority.low:
        return Colors.green;
    }
  }
}
