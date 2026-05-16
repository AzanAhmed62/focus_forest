class LeaderboardEntry {
  final String id, name, avatarEmoji;
  final int totalPoints, currentStreak, totalFocusMinutes, level;
  final bool isCurrentUser;
  const LeaderboardEntry({required this.id,required this.name,required this.avatarEmoji,
    required this.totalPoints,required this.currentStreak,required this.totalFocusMinutes,
    required this.level,this.isCurrentUser=false});
}
enum LeaderboardSort { points, streak, focusTime }
