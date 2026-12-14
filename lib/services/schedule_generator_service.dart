import '../models/exam_model.dart';
import '../models/schedule_entry_model.dart';

/// Generates a smart study schedule based on upcoming exams.
class ScheduleGeneratorService {
  /// Generate study sessions for all upcoming exams.
  ///
  /// Algorithm:
  /// - For each upcoming exam, distribute study time across remaining days
  /// - Higher target scores get more study minutes
  /// - Closer exams get higher priority
  List<ScheduleEntry> generateSchedule(List<ExamModel> exams) {
    final List<ScheduleEntry> schedule = [];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Only future exams
    final upcoming = exams.where((e) => e.daysRemaining > 0).toList();
    if (upcoming.isEmpty) return schedule;

    // Sort by exam date (nearest first)
    upcoming.sort((a, b) => a.examDate.compareTo(b.examDate));

    // Generate sessions for the next 7 days
    for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
      final sessionDate = today.add(Duration(days: dayOffset));

      for (final exam in upcoming) {
        final examDay =
            DateTime(exam.examDate.year, exam.examDate.month, exam.examDate.day);

        // Only schedule if this day is before the exam
        if (sessionDate.isBefore(examDay)) {
          final daysLeft = examDay.difference(sessionDate).inDays;

          // Base study minutes: 30-90 min scaled by target score and urgency
          int minutes = _calculateMinutes(exam.targetScore, daysLeft);

          String tip = _generateTip(exam.subject, daysLeft, exam.targetScore);

          schedule.add(ScheduleEntry(
            subject: exam.subject,
            date: sessionDate,
            studyMinutes: minutes,
            tip: tip,
          ));
        }
      }
    }

    // Sort by date, then by study minutes (most urgent first)
    schedule.sort((a, b) {
      final dateCompare = a.date.compareTo(b.date);
      if (dateCompare != 0) return dateCompare;
      return b.studyMinutes.compareTo(a.studyMinutes);
    });

    return schedule;
  }

  int _calculateMinutes(double targetScore, int daysLeft) {
    // Higher target → more time needed
    double scoreFactor = (targetScore / 100).clamp(0.3, 1.0);

    // Urgency: fewer days → more study per day
    double urgencyFactor;
    if (daysLeft <= 2) {
      urgencyFactor = 1.5;
    } else if (daysLeft <= 5) {
      urgencyFactor = 1.2;
    } else if (daysLeft <= 10) {
      urgencyFactor = 1.0;
    } else {
      urgencyFactor = 0.8;
    }

    int minutes = (60 * scoreFactor * urgencyFactor).round();
    return minutes.clamp(20, 120);
  }

  String _generateTip(String subject, int daysLeft, double targetScore) {
    if (daysLeft <= 2) {
      return 'Final revision for $subject — focus on weak areas';
    } else if (daysLeft <= 5) {
      return 'Practice problems & past papers for $subject';
    } else if (targetScore >= 80) {
      return 'Deep study session — aim for ${targetScore.toStringAsFixed(0)}% in $subject';
    } else {
      return 'Review key concepts in $subject';
    }
  }
}
