import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/daily_stats_model.dart';
import '../models/focus_session_model.dart';
import '../services/storage_service.dart';

class StatsState {
  final List<DailyStatsModel> weeklyStats;
  final List<FocusSessionModel> recentSessions;
  final Map<String, DailyStatsModel> allStatsMap;
  final bool isLoading;
  const StatsState({
    this.weeklyStats = const [],
    this.recentSessions = const [],
    this.allStatsMap = const {},
    this.isLoading = true,
  });
  int get totalWeeklyMinutes =>
      weeklyStats.fold(0, (s, e) => s + e.focusMinutes);
  int get totalWeeklySessions =>
      weeklyStats.fold(0, (s, e) => s + e.sessionsCompleted);
  int get totalWeeklyChallenges =>
      weeklyStats.fold(0, (s, e) => s + e.challengesCompleted);
  DailyStatsModel get today => weeklyStats.isNotEmpty
      ? weeklyStats.first
      : DailyStatsModel.empty(DailyStatsModel.keyForDate(DateTime.now()));
  StatsState copyWith({
    List<DailyStatsModel>? weeklyStats,
    List<FocusSessionModel>? recentSessions,
    Map<String, DailyStatsModel>? allStatsMap,
    bool? isLoading,
  }) => StatsState(
    weeklyStats: weeklyStats ?? this.weeklyStats,
    recentSessions: recentSessions ?? this.recentSessions,
    allStatsMap: allStatsMap ?? this.allStatsMap,
    isLoading: isLoading ?? this.isLoading,
  );
}

class StatsNotifier extends StateNotifier<StatsState> {
  final StorageService _storage;
  StatsNotifier(this._storage) : super(const StatsState()) {
    load();
  }
  void load() {
    final weekly = _storage.loadRecentStats(days: 7);
    final sessions = _storage
        .loadSessions()
        .where((s) => s.isCompleted)
        .take(20)
        .toList();
    final allMap = _storage.loadAllStatsMap(days: 90);
    state = StatsState(
      weeklyStats: weekly,
      recentSessions: sessions,
      allStatsMap: allMap,
      isLoading: false,
    );
  }

  void refresh() => load();
}

final statsProvider = StateNotifierProvider<StatsNotifier, StatsState>(
  (ref) => StatsNotifier(ref.read(storageServiceProvider)),
);
