class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String? profileImageUrl;
  final String classSelection;
  final String? semester;

  // ── Gamification Fields ──────────────────────────────────────────────────
  final int xpPoints;
  final int currentStreak;
  final int highestStreak;
  final DateTime? lastActiveDate;
  final double goalPercentage;

  // ── Notification Settings ────────────────────────────────────────────────
  final bool notificationsEnabled;
  final String reminderTime; // Format: "HH:mm"

  // ── Role Based Access Control ────────────────────────────────────────────
  final String role;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    this.profileImageUrl,
    required this.classSelection,
    this.semester,
    this.xpPoints = 0,
    this.currentStreak = 0,
    this.highestStreak = 0,
    this.lastActiveDate,
    this.goalPercentage = 0.0,
    this.notificationsEnabled = true,
    this.reminderTime = "18:00",
    this.role = 'user',
  });

  UserModel copyWith({
    String? uid,
    String? fullName,
    String? email,
    String? profileImageUrl,
    String? classSelection,
    String? semester,
    int? xpPoints,
    int? currentStreak,
    int? highestStreak,
    DateTime? lastActiveDate,
    double? goalPercentage,
    bool? notificationsEnabled,
    String? reminderTime,
    String? role,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      classSelection: classSelection ?? this.classSelection,
      semester: semester ?? this.semester,
      xpPoints: xpPoints ?? this.xpPoints,
      currentStreak: currentStreak ?? this.currentStreak,
      highestStreak: highestStreak ?? this.highestStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      goalPercentage: goalPercentage ?? this.goalPercentage,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'profileImageUrl': profileImageUrl,
      'classSelection': classSelection,
      'semester': semester,
      'createdAt': DateTime.now().toIso8601String(),
      // Gamification
      'xpPoints': xpPoints,
      'currentStreak': currentStreak,
      'highestStreak': highestStreak,
      'lastActiveDate': lastActiveDate?.toIso8601String(),
      'goalPercentage': goalPercentage,
      // Notifications
      'notificationsEnabled': notificationsEnabled,
      'reminderTime': reminderTime,
      // Role
      'role': role,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      profileImageUrl: map['profileImageUrl'],
      classSelection: map['classSelection'] ?? '',
      semester: map['semester'],
      // Gamification
      xpPoints: (map['xpPoints'] ?? 0) as int,
      currentStreak: (map['currentStreak'] ?? 0) as int,
      highestStreak: (map['highestStreak'] ?? 0) as int,
      lastActiveDate: map['lastActiveDate'] != null
          ? DateTime.tryParse(map['lastActiveDate'])
          : null,
      goalPercentage: (map['goalPercentage'] ?? 0.0).toDouble(),
      // Notifications
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      reminderTime: map['reminderTime'] ?? '18:00',
      // Role
      role: map['role'] ?? 'user',
    );
  }
}
