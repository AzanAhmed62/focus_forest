class DailyStatsModel {
  final String dateKey;
  final int focusMinutes,
      sessionsCompleted,
      challengesCompleted,
      pointsEarned,
      streakAtEndOfDay;

  const DailyStatsModel({
    required this.dateKey,
    this.focusMinutes = 0,
    this.sessionsCompleted = 0,
    this.challengesCompleted = 0,
    this.pointsEarned = 0,
    this.streakAtEndOfDay = 0,
  });

  DailyStatsModel copyWith({
    int? focusMinutes,
    int? sessionsCompleted,
    int? challengesCompleted,
    int? pointsEarned,
    int? streakAtEndOfDay,
  }) => DailyStatsModel(
    dateKey: dateKey,
    focusMinutes: focusMinutes ?? this.focusMinutes,
    sessionsCompleted: sessionsCompleted ?? this.sessionsCompleted,
    challengesCompleted: challengesCompleted ?? this.challengesCompleted,
    pointsEarned: pointsEarned ?? this.pointsEarned,
    streakAtEndOfDay: streakAtEndOfDay ?? this.streakAtEndOfDay,
  );

  Map<String, dynamic> toJson() => {
    'dateKey': dateKey,
    'focusMinutes': focusMinutes,
    'sessionsCompleted': sessionsCompleted,
    'challengesCompleted': challengesCompleted,
    'pointsEarned': pointsEarned,
    'streakAtEndOfDay': streakAtEndOfDay,
  };

  factory DailyStatsModel.fromJson(Map<String, dynamic> j) => DailyStatsModel(
    dateKey: j['dateKey'] as String,
    focusMinutes: j['focusMinutes'] as int? ?? 0,
    sessionsCompleted: j['sessionsCompleted'] as int? ?? 0,
    challengesCompleted: j['challengesCompleted'] as int? ?? 0,
    pointsEarned: j['pointsEarned'] as int? ?? 0,
    streakAtEndOfDay: j['streakAtEndOfDay'] as int? ?? 0,
  );

  factory DailyStatsModel.empty(String key) => DailyStatsModel(dateKey: key);

  static String keyForDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, "0")}-${d.day.toString().padLeft(2, "0")}';
}
