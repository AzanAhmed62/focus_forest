
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/focus_session_model.dart';
import '../models/challenge_model.dart';
import '../models/daily_stats_model.dart';
import '../../core/constants/app_constants.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override in ProviderScope');
});
final storageServiceProvider = Provider<StorageService>((ref) =>
    StorageService(ref.watch(sharedPreferencesProvider)));

class StorageService {
  final SharedPreferences _prefs;
  StorageService(this._prefs);
  SharedPreferences get prefs => _prefs;

  UserModel? loadUser() {
    final s = _prefs.getString(StorageKeys.userData);
    if (s == null) return null;
    try { return UserModel.fromJsonString(s); } catch (_) { return null; }
  }
  Future<void> saveUser(UserModel u) => _prefs.setString(StorageKeys.userData, u.toJsonString());

  bool get isOnboardingComplete => _prefs.getBool(StorageKeys.onboardingDone) ?? false;
  Future<void> markOnboardingComplete() => _prefs.setBool(StorageKeys.onboardingDone, true);

  List<FocusSessionModel> loadSessions() {
    final s = _prefs.getString(StorageKeys.sessions);
    if (s == null) return [];
    try {
      return (jsonDecode(s) as List)
          .map((e) => FocusSessionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) { return []; }
  }
  Future<void> saveSession(FocusSessionModel session) async {
    final sessions = loadSessions();
    final idx = sessions.indexWhere((s) => s.id == session.id);
    if (idx >= 0) sessions[idx] = session; else sessions.insert(0, session);
    await _prefs.setString(StorageKeys.sessions,
        jsonEncode(sessions.take(200).map((s) => s.toJson()).toList()));
  }

  List<ChallengeModel> loadChallenges() {
    final s = _prefs.getString(StorageKeys.challenges);
    if (s == null) return [];
    try {
      return (jsonDecode(s) as List)
          .map((e) => ChallengeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) { return []; }
  }
  Future<void> saveChallenges(List<ChallengeModel> c) =>
      _prefs.setString(StorageKeys.challenges, jsonEncode(c.map((x) => x.toJson()).toList()));

  DailyStatsModel loadDailyStats(DateTime date) {
    final key = StorageKeys.dailyStatsPrefix + DailyStatsModel.keyForDate(date);
    final s = _prefs.getString(key);
    if (s == null) return DailyStatsModel.empty(DailyStatsModel.keyForDate(date));
    try { return DailyStatsModel.fromJson(jsonDecode(s) as Map<String, dynamic>); }
    catch (_) { return DailyStatsModel.empty(DailyStatsModel.keyForDate(date)); }
  }
  Future<void> saveDailyStats(DailyStatsModel stats) =>
      _prefs.setString(StorageKeys.dailyStatsPrefix + stats.dateKey, jsonEncode(stats.toJson()));

  List<DailyStatsModel> loadRecentStats({int days = 7}) {
    final now = DateTime.now();
    return List.generate(days, (i) => loadDailyStats(now.subtract(Duration(days: i))));
  }

  Map<String, DailyStatsModel> loadAllStatsMap({int days = 365}) {
    final map = <String, DailyStatsModel>{};
    final now = DateTime.now();
    for (int i = 0; i < days; i++) {
      final d = now.subtract(Duration(days: i));
      final key = DailyStatsModel.keyForDate(d);
      final s = _prefs.getString(StorageKeys.dailyStatsPrefix + key);
      if (s != null) {
        try { map[key] = DailyStatsModel.fromJson(jsonDecode(s) as Map<String, dynamic>); }
        catch (_) {}
      }
    }
    return map;
  }

  bool get notificationsEnabled => _prefs.getBool(StorageKeys.notificationsEnabled) ?? true;
  Future<void> setNotificationsEnabled(bool v) => _prefs.setBool(StorageKeys.notificationsEnabled, v);
  int get dailyGoalMinutes => _prefs.getInt(StorageKeys.dailyGoalMinutes) ?? 60;
  Future<void> setDailyGoalMinutes(int m) => _prefs.setInt(StorageKeys.dailyGoalMinutes, m);
}
