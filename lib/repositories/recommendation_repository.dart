import 'package:flutter/material.dart';
import '../models/recommendation_model.dart';
import '../models/subject_model.dart';
import '../models/task_model.dart';
import '../models/exam_model.dart';

/// Generates dynamic, data-driven recommendations.
/// No Firestore access — all data is injected by the ViewModel.
class RecommendationRepository {
  List<RecommendationModel> generate({
    required List<SubjectModel> subjects,
    required List<TaskModel> tasks,
    required List<ExamModel> exams,
    required int currentStreak,
    required int xpPoints,
    required double goalPercentage,
  }) {
    final List<RecommendationModel> recs = [];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // ── 1. Overdue tasks ──────────────────────────────────────────────────
    final overdue =
        tasks.where((t) => !t.isCompleted && t.dueDate.isBefore(today)).toList();
    if (overdue.isNotEmpty) {
      recs.add(RecommendationModel(
        title: 'You have ${overdue.length} overdue task${overdue.length > 1 ? 's' : ''}',
        detail:
            'The following tasks are past their due date:\n\n'
            '${overdue.map((t) => '• ${t.title} (due ${_fmtDate(t.dueDate)})').join('\n')}\n\n'
            'Try to complete them today to stay on track and earn XP.',
        priority: RecommendationPriority.high,
        duration: '${overdue.length * 15} min',
        icon: Icons.warning_amber_rounded,
      ));
    }

    // ── 2. Upcoming exams (within 7 days) ─────────────────────────────────
    final upcomingExams = exams.where((e) {
      final examDay = DateTime(e.examDate.year, e.examDate.month, e.examDate.day);
      final diff = examDay.difference(today).inDays;
      return diff >= 0 && diff <= 7;
    }).toList()
      ..sort((a, b) => a.examDate.compareTo(b.examDate));

    for (final exam in upcomingExams) {
      final days = DateTime(exam.examDate.year, exam.examDate.month, exam.examDate.day)
          .difference(today)
          .inDays;
      final urgency = days <= 2
          ? RecommendationPriority.high
          : days <= 5
              ? RecommendationPriority.medium
              : RecommendationPriority.low;
      recs.add(RecommendationModel(
        title: '${exam.subject} exam in $days day${days != 1 ? 's' : ''}',
        detail:
            'Your ${exam.subject} exam is scheduled for ${_fmtDate(exam.examDate)}.\n\n'
            'Target score: ${exam.targetScore}\n\n'
            '${days <= 2 ? 'This is very close! Focus all study time on this subject today.' : 'Start revising key concepts and practice problems now.'}',
        priority: urgency,
        duration: '${(days <= 2 ? 45 : 30)} min',
        icon: Icons.event_note,
      ));
    }

    // ── 3. Low-scoring subjects ───────────────────────────────────────────
    for (final subject in subjects) {
      if (subject.targetScore > 0) {
        final ratio = subject.currentScore / subject.targetScore;
        if (ratio < 0.5) {
          recs.add(RecommendationModel(
            title: 'Spend 30 minutes on ${subject.subjectName}',
            detail:
                'Your current score in ${subject.subjectName} is ${subject.currentScore}/${subject.targetScore} '
                '(${(ratio * 100).toStringAsFixed(0)}%).\n\n'
                'This is below 50% of your target. Regular practice will help you improve. '
                'Focus on weak areas and review recent lessons.',
            priority: RecommendationPriority.high,
            duration: '30 min',
            icon: Icons.trending_down,
          ));
        } else if (ratio < 0.75) {
          recs.add(RecommendationModel(
            title: 'Review ${subject.subjectName} to hit your target',
            detail:
                'Your current score in ${subject.subjectName} is ${subject.currentScore}/${subject.targetScore} '
                '(${(ratio * 100).toStringAsFixed(0)}%).\n\n'
                'You\'re making progress but still below your target. '
                'A focused 20-minute session could help close the gap.',
            priority: RecommendationPriority.medium,
            duration: '20 min',
            icon: Icons.trending_neutral,
          ));
        }
      }
    }

    // ── 4. Pending tasks due soon (today or tomorrow) ─────────────────────
    final dueSoon = tasks.where((t) {
      if (t.isCompleted) return false;
      final dueDay = DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day);
      final diff = dueDay.difference(today).inDays;
      return diff >= 0 && diff <= 1;
    }).toList();
    if (dueSoon.isNotEmpty) {
      recs.add(RecommendationModel(
        title: '${dueSoon.length} task${dueSoon.length > 1 ? 's' : ''} due today/tomorrow',
        detail:
            'These tasks need your attention:\n\n'
            '${dueSoon.map((t) => '• ${t.title} (due ${_fmtDate(t.dueDate)}) — ${t.xpReward} XP').join('\n')}\n\n'
            'Complete them to earn XP and keep your streak alive!',
        priority: RecommendationPriority.medium,
        duration: '${dueSoon.length * 15} min',
        icon: Icons.assignment_late,
      ));
    }

    // ── 5. Streak motivation ──────────────────────────────────────────────
    if (currentStreak >= 3) {
      recs.add(RecommendationModel(
        title: '🔥 $currentStreak-day streak! Keep it going!',
        detail:
            'You\'ve been active for $currentStreak consecutive days!\n\n'
            'Complete at least one task or study session today to maintain your streak. '
            'Consistency is the key to academic success.',
        priority: RecommendationPriority.low,
        duration: '5 min',
        icon: Icons.local_fire_department,
      ));
    } else if (currentStreak == 0) {
      recs.add(RecommendationModel(
        title: 'Start a new streak today!',
        detail:
            'Your streak has been reset. No worries — today is a fresh start!\n\n'
            'Open a subject, complete a task, or review for an exam to begin '
            'building your streak again.',
        priority: RecommendationPriority.medium,
        duration: '10 min',
        icon: Icons.restart_alt,
      ));
    }

    // ── 6. Goal progress ──────────────────────────────────────────────────
    if (goalPercentage < 30 && subjects.isNotEmpty) {
      recs.add(RecommendationModel(
        title: 'Your goal progress is at ${goalPercentage.toStringAsFixed(0)}%',
        detail:
            'You\'re currently at ${goalPercentage.toStringAsFixed(1)}% of your subject targets.\n\n'
            'Focus on improving your weakest subjects first. Even small score improvements '
            'across subjects will raise your overall goal progress significantly.',
        priority: RecommendationPriority.high,
        duration: '30 min',
        icon: Icons.track_changes,
      ));
    } else if (goalPercentage >= 80 && subjects.isNotEmpty) {
      recs.add(RecommendationModel(
        title: '🎯 Almost there! Goal at ${goalPercentage.toStringAsFixed(0)}%',
        detail:
            'Excellent work! You\'re at ${goalPercentage.toStringAsFixed(1)}% of your targets.\n\n'
            'A final push on your remaining subjects will help you reach 100%. '
            'Keep up the great work!',
        priority: RecommendationPriority.low,
        duration: '15 min',
        icon: Icons.emoji_events,
      ));
    }

    // ── 7. XP milestones ──────────────────────────────────────────────────
    if (xpPoints > 0) {
      final nextMilestone = ((xpPoints ~/ 100) + 1) * 100;
      final remaining = nextMilestone - xpPoints;
      if (remaining <= 30) {
        recs.add(RecommendationModel(
          title: 'Only $remaining XP to reach $nextMilestone XP!',
          detail:
              'You currently have $xpPoints XP. Complete ${(remaining / 15).ceil()} '
              'more task${(remaining / 15).ceil() > 1 ? 's' : ''} to reach the $nextMilestone XP milestone!\n\n'
              'Each completed task earns you 15 XP.',
          priority: RecommendationPriority.low,
          duration: '10 min',
          icon: Icons.star,
        ));
      }
    }

    // ── 8. Empty state fallback ───────────────────────────────────────────
    if (recs.isEmpty) {
      recs.add(const RecommendationModel(
        title: 'Looking great! Add subjects or tasks to get tips.',
        detail:
            'You\'re all caught up! Add subjects, create tasks, or schedule exams '
            'and the AI will automatically generate personalized recommendations '
            'based on your study data.',
        priority: RecommendationPriority.low,
        duration: '—',
        icon: Icons.check_circle_outline,
      ));
    }

    // Sort: high first, then medium, then low
    recs.sort((a, b) => a.priority.index.compareTo(b.priority.index));

    return recs;
  }

  String _fmtDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}
