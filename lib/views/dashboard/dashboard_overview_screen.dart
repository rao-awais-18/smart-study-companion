import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_study_companion/core/theme/app_colors.dart';
import 'package:smart_study_companion/models/exam_model.dart';
import 'package:smart_study_companion/models/task_model.dart';
import 'package:smart_study_companion/models/schedule_entry_model.dart';
import 'package:smart_study_companion/services/schedule_generator_service.dart';
import 'package:smart_study_companion/viewmodels/exam_viewmodel.dart';
import 'package:smart_study_companion/viewmodels/task_viewmodel.dart';
import 'package:smart_study_companion/viewmodels/gamification_viewmodel.dart';

class DashboardOverviewScreen extends StatelessWidget {
  const DashboardOverviewScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final gamVm = Provider.of<GamificationViewModel>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Header ─────────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: AppColors.primary,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryStart, AppColors.primaryEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.dashboard_rounded,
                                color: Colors.white, size: 28),
                            const SizedBox(width: 12),
                            const Text(
                              'Dashboard',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Your study overview & smart schedule',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Body ───────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Quick Stats Row ─────────────────────────────────────
                  Row(
                    children: [
                      _miniStat(Icons.emoji_events, Colors.amber,
                          '${gamVm.xpPoints}', 'XP'),
                      const SizedBox(width: 12),
                      _miniStat(Icons.local_fire_department, Colors.orange,
                          '${gamVm.currentStreak}', 'Streak'),
                      const SizedBox(width: 12),
                      _miniStat(Icons.track_changes, AppColors.success,
                          '${gamVm.goalPercentage.toStringAsFixed(0)}%', 'Goal'),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ── Tasks Summary ───────────────────────────────────────
                  _buildSectionTitle('Tasks Overview', Icons.task_alt),
                  const SizedBox(height: 12),
                  _buildTasksSummary(),

                  const SizedBox(height: 28),

                  // ── Upcoming Exams ──────────────────────────────────────
                  _buildSectionTitle('Upcoming Exams', Icons.event_note),
                  const SizedBox(height: 12),
                  _buildUpcomingExams(),

                  const SizedBox(height: 28),

                  // ── Smart Schedule ──────────────────────────────────────
                  _buildSectionTitle(
                      'Smart Study Schedule', Icons.auto_awesome),
                  const SizedBox(height: 4),
                  Text(
                    'Auto-generated from your exams',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 12),
                  _buildSmartSchedule(),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Mini stat card ──────────────────────────────────────────────────────
  Widget _miniStat(
      IconData icon, Color color, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(value,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  // ── Section title ───────────────────────────────────────────────────────
  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // ── Tasks Summary (stream-backed) ──────────────────────────────────────
  Widget _buildTasksSummary() {
    return Consumer<TaskViewModel>(
      builder: (context, taskVm, _) {
        return StreamBuilder<List<TaskModel>>(
          stream: taskVm.tasksStream,
          builder: (context, snapshot) {
            final tasks = snapshot.data ?? [];
            final total = tasks.length;
            final done = tasks.where((t) => t.isCompleted).length;
            final pending = total - done;
            final progress = total > 0 ? done / total : 0.0;

            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _taskStatChip('Total', '$total', AppColors.primary),
                      _taskStatChip('Done', '$done', AppColors.success),
                      _taskStatChip('Pending', '$pending', Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(progress * 100).toStringAsFixed(0)}% tasks completed',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _taskStatChip(String label, String value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(value,
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }

  // ── Upcoming Exams (stream-backed) ─────────────────────────────────────
  Widget _buildUpcomingExams() {
    return Consumer<ExamViewModel>(
      builder: (context, examVm, _) {
        return StreamBuilder<List<ExamModel>>(
          stream: examVm.examsStream,
          builder: (context, snapshot) {
            final exams = snapshot.data ?? [];
            final upcoming =
                exams.where((e) => e.daysRemaining > 0).toList();

            if (upcoming.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text('No upcoming exams',
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
              );
            }

            // Show at most 3
            final shown = upcoming.take(3).toList();
            return Column(
              children: shown.map((exam) {
                final days = exam.daysRemaining;
                final isUrgent = days <= 3;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: isUrgent
                        ? Border.all(
                            color: Colors.orange.withOpacity(0.4),
                            width: 1.5)
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: (isUrgent ? Colors.orange : AppColors.primary)
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            '$days',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color:
                                  isUrgent ? Colors.orange : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(exam.subject,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                    color: AppColors.textPrimary)),
                            const SizedBox(height: 2),
                            Text(
                              '$days day${days == 1 ? '' : 's'} left · Target ${exam.targetScore.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        );
      },
    );
  }

  // ── Smart Schedule (generated from exams) ──────────────────────────────
  Widget _buildSmartSchedule() {
    return Consumer<ExamViewModel>(
      builder: (context, examVm, _) {
        return StreamBuilder<List<ExamModel>>(
          stream: examVm.examsStream,
          builder: (context, snapshot) {
            final exams = snapshot.data ?? [];
            final service = ScheduleGeneratorService();
            final schedule = service.generateSchedule(exams);

            if (schedule.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text('Add exams to generate a study schedule',
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
              );
            }

            // Group by date
            final Map<String, List<ScheduleEntry>> grouped = {};
            for (final entry in schedule) {
              final key = _dayLabel(entry.date);
              grouped.putIfAbsent(key, () => []);
              grouped[key]!.add(entry);
            }

            return Column(
              children: grouped.entries.map((group) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Day label
                    Container(
                      margin: const EdgeInsets.only(bottom: 8, top: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        group.key,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    ...group.value.map((entry) => _scheduleCard(entry)),
                    const SizedBox(height: 8),
                  ],
                );
              }).toList(),
            );
          },
        );
      },
    );
  }

  Widget _scheduleCard(ScheduleEntry entry) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryStart, AppColors.primaryEnd],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(Icons.menu_book, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.subject,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.tip,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${entry.studyMinutes}m',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _dayLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = d.difference(today).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';

    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}';
  }
}
