import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:smart_study_companion/core/theme/app_colors.dart';
import 'package:smart_study_companion/models/task_model.dart';
import 'package:smart_study_companion/models/subject_model.dart';
import 'package:smart_study_companion/viewmodels/task_viewmodel.dart';
import 'package:smart_study_companion/viewmodels/subject_viewmodel.dart';
import 'package:smart_study_companion/viewmodels/gamification_viewmodel.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header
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
                            const Icon(Icons.analytics_outlined, color: Colors.white, size: 28),
                            const SizedBox(width: 12),
                            const Text(
                              'Analytics',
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
                          'Track your progress and performance',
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

          // Body
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildSectionTitle('Weekly Study Hours', Icons.bar_chart),
                  const SizedBox(height: 16),
                  _buildWeeklyStudyChart(),
                  
                  const SizedBox(height: 32),
                  _buildSectionTitle('Subject Performance', Icons.insights),
                  const SizedBox(height: 16),
                  _buildSubjectPerformanceChart(),

                  const SizedBox(height: 32),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            _buildSectionTitle('Tasks Goal', Icons.track_changes, small: true),
                            const SizedBox(height: 12),
                            _buildGoalCompletionChart(),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          children: [
                            _buildSectionTitle('XP Progress', Icons.military_tech, small: true),
                            const SizedBox(height: 12),
                            _buildXPProgressChart(),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, {bool small = false}) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: small ? 18 : 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: small ? 16 : 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // --- 1. Weekly Study Hours Graph (Derived from Tasks) ---
  Widget _buildWeeklyStudyChart() {
    return Consumer<TaskViewModel>(
      builder: (context, taskVm, _) {
        return StreamBuilder<List<TaskModel>>(
          stream: taskVm.tasksStream,
          builder: (context, snapshot) {
            final tasks = snapshot.data ?? [];
            
            // Derive data: last 7 days
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);
            List<double> dailyHours = List.filled(7, 0.0);

            for (var task in tasks) {
              if (!task.isCompleted) continue;
              final diff = today.difference(DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day)).inDays;
              if (diff >= 0 && diff < 7) {
                dailyHours[6 - diff] += 1.5; // Assume 1.5 hours per task
              }
            }

            return _chartCard(
              height: 220,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: dailyHours.reduce((a, b) => a > b ? a : b) < 5 ? 5 : null,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final daysAgo = 6 - value.toInt();
                          final date = today.subtract(Duration(days: daysAgo));
                          final dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              dayLabels[date.weekday - 1],
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          if (value % 1 != 0) return const SizedBox();
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(7, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: dailyHours[i],
                          gradient: const LinearGradient(colors: [AppColors.primaryStart, AppColors.primaryEnd], begin: Alignment.bottomCenter, end: Alignment.topCenter),
                          width: 14,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- 2. Subject Performance Graph ---
  Widget _buildSubjectPerformanceChart() {
    return Consumer<SubjectViewModel>(
      builder: (context, subjectVm, _) {
        return StreamBuilder<List<SubjectModel>>(
          stream: subjectVm.subjectsStream,
          builder: (context, snapshot) {
            final subjects = snapshot.data ?? [];

            if (subjects.isEmpty) {
              return _chartCard(
                height: 220,
                child: const Center(child: Text('No subjects added', style: TextStyle(color: AppColors.textSecondary))),
              );
            }

            return _chartCard(
              height: 240,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 100,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx >= subjects.length) return const SizedBox();
                          String title = subjects[idx].subjectName;
                          if (title.length > 5) title = '${title.substring(0, 4)}.';
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              title,
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: 20,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 20,
                    getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.shade200, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(subjects.length, (i) {
                    return BarChartGroupData(
                      x: i,
                      barsSpace: 4,
                      barRods: [
                        BarChartRodData(
                          toY: subjects[i].currentScore,
                          color: AppColors.primary,
                          width: 12,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        BarChartRodData(
                          toY: subjects[i].targetScore,
                          color: Colors.orange.shade300,
                          width: 12,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- 3. Goal Completion Graph ---
  Widget _buildGoalCompletionChart() {
    return Consumer<TaskViewModel>(
      builder: (context, taskVm, _) {
        return StreamBuilder<List<TaskModel>>(
          stream: taskVm.tasksStream,
          builder: (context, snapshot) {
            final tasks = snapshot.data ?? [];
            final total = tasks.length;
            final done = tasks.where((t) => t.isCompleted).length;
            final pending = total - done;

            if (total == 0) {
              return _chartCard(height: 160, child: const Center(child: Text('No tasks', style: TextStyle(color: AppColors.textSecondary))));
            }

            return _chartCard(
              height: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 0,
                      centerSpaceRadius: 36,
                      sections: [
                        PieChartSectionData(
                          color: AppColors.success,
                          value: done.toDouble(),
                          title: '',
                          radius: 14,
                        ),
                        PieChartSectionData(
                          color: Colors.grey.shade200,
                          value: pending.toDouble(),
                          title: '',
                          radius: 14,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${((done / total) * 100).toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const Text('Done', style: TextStyle(color: AppColors.textSecondary, fontSize: 10)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- 4. XP Progress Graph ---
  Widget _buildXPProgressChart() {
    return Consumer<GamificationViewModel>(
      builder: (context, gamVm, _) {
        final currentXP = gamVm.xpPoints;
        final nextLevelXP = ((currentXP ~/ 1000) + 1) * 1000;
        final progress = currentXP % 1000;
        final remaining = 1000 - progress;

        return _chartCard(
          height: 160,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  startDegreeOffset: 180,
                  sectionsSpace: 0,
                  centerSpaceRadius: 36,
                  sections: [
                    PieChartSectionData(
                      color: Colors.amber,
                      value: progress.toDouble(),
                      title: '',
                      radius: 14,
                    ),
                    PieChartSectionData(
                      color: Colors.grey.shade200,
                      value: remaining.toDouble(),
                      title: '',
                      radius: 14,
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 20),
                  Text('$currentXP', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const Text('XP', style: TextStyle(color: AppColors.textSecondary, fontSize: 10)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _chartCard({required double height, required Widget child}) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(16),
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
      child: child,
    );
  }
}
