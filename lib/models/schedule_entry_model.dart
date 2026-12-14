/// A single generated study session entry.
class ScheduleEntry {
  final String subject;
  final DateTime date;
  final int studyMinutes;
  final String tip;

  const ScheduleEntry({
    required this.subject,
    required this.date,
    required this.studyMinutes,
    required this.tip,
  });
}
