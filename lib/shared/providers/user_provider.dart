
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../../core/constants/app_constants.dart';

class UserState {
  final UserModel? user;
  final bool isLoading;
  final List<String> newlyUnlockedBadgeIds;
  const UserState({this.user, this.isLoading=true, this.newlyUnlockedBadgeIds=const[]});
  bool get hasUser => user != null;
  bool get isOnboarded => user?.isOnboardingComplete ?? false;
  UserState copyWith({UserModel? user, bool? isLoading, List<String>? newlyUnlockedBadgeIds}) =>
      UserState(user:user??this.user, isLoading:isLoading??this.isLoading,
          newlyUnlockedBadgeIds:newlyUnlockedBadgeIds??this.newlyUnlockedBadgeIds);
}

class UserNotifier extends StateNotifier<UserState> {
  final StorageService _storage;
  UserNotifier(this._storage) : super(const UserState()) { _load(); }

  void _load() {
    final user = _storage.loadUser();
    state = UserState(user:user, isLoading:false);
  }

  Future<void> completeOnboarding({required String name, required int dailyGoalMinutes}) async {
    final user = UserModel.newUser(name:name).copyWith(
        isOnboardingComplete:true, dailyGoalMinutes:dailyGoalMinutes);
    await _storage.saveUser(user);
    await _storage.markOnboardingComplete();
    state = state.copyWith(user:user, isLoading:false);
  }

  Future<void> awardPoints(int points) async {
    final user = state.user; if (user == null) return;
    int newXp = user.xp + points, newLevel = user.level;
    while (newXp >= AppPoints.xpForLevel(newLevel)) {
      newXp -= AppPoints.xpForLevel(newLevel); newLevel++;
    }
    final updated = user.copyWith(totalPoints:user.totalPoints+points, xp:newXp, level:newLevel);
    await _storage.saveUser(updated);
    state = state.copyWith(user:updated);
    await _checkBadges(updated);
  }

  Future<bool> spendPoints(int cost) async {
    final user = state.user; if (user == null || user.totalPoints < cost) return false;
    final updated = user.copyWith(totalPoints:user.totalPoints-cost);
    await _storage.saveUser(updated); state = state.copyWith(user:updated); return true;
  }

  Future<void> recordSessionCompleted(int minutes) async {
    final user = state.user; if (user == null) return;
    final updated = user.copyWith(totalFocusMinutes:user.totalFocusMinutes+minutes,
        totalSessionsCompleted:user.totalSessionsCompleted+1);
    await _storage.saveUser(updated); state = state.copyWith(user:updated);
    await _updateDailyStats(minutes:minutes, sessions:1);
    await _checkBadges(updated);
  }

  Future<void> recordChallengeCompleted() async {
    final user = state.user; if (user == null) return;
    final updated = user.copyWith(totalChallengesCompleted:user.totalChallengesCompleted+1);
    await _storage.saveUser(updated); state = state.copyWith(user:updated);
    await _updateDailyStats(challenges:1); await _checkBadges(updated);
  }

  Future<void> updateStreak() async {
    final user = state.user; if (user == null) return;
    final today = DateTime.now(); final lastActive = user.lastActiveDate;
    int newStreak = user.currentStreak;
    if (lastActive == null) { newStreak = 1; }
    else {
      final diff = _daysBetween(lastActive, today);
      if (diff == 0) {
        return;
      } else if (diff == 1) newStreak = user.currentStreak + 1;
      else newStreak = 1;
    }
    final newLongest = newStreak > user.longestStreak ? newStreak : user.longestStreak;
    int bonus = 0;
    if (newStreak % 7 == 0) bonus = AppPoints.streakBonus * (newStreak ~/ 7);
    final updated = user.copyWith(currentStreak:newStreak, longestStreak:newLongest,
        lastActiveDate:today, totalPoints:bonus>0?user.totalPoints+bonus:null);
    await _storage.saveUser(updated); state = state.copyWith(user:updated);
    await _checkBadges(updated);
  }

  Future<void> _updateDailyStats({int minutes=0, int sessions=0, int challenges=0}) async {
    final today = DateTime.now();
    final stats = _storage.loadDailyStats(today);
    await _storage.saveDailyStats(stats.copyWith(
        focusMinutes:stats.focusMinutes+minutes,
        sessionsCompleted:stats.sessionsCompleted+sessions,
        challengesCompleted:stats.challengesCompleted+challenges));
  }

  Future<void> _checkBadges(UserModel user) async {
    final earned = List<String>.from(user.earnedBadgeIds);
    final newBadges = <String>[];
    void check(String id, bool cond) {
      if (cond && !earned.contains(id)) { earned.add(id); newBadges.add(id); }
    }
    check('first_session', user.totalSessionsCompleted >= 1);
    check('streak_3',      user.currentStreak >= 3);
    check('streak_7',      user.currentStreak >= 7);
    check('streak_30',     user.currentStreak >= 30);
    check('sessions_10',   user.totalSessionsCompleted >= 10);
    check('sessions_50',   user.totalSessionsCompleted >= 50);
    check('hours_10',      user.totalFocusMinutes >= 600);
    check('challenges_5',  user.totalChallengesCompleted >= 5);
    check('level_5',       user.level >= 5);
    if (newBadges.isNotEmpty) {
      final updated = user.copyWith(earnedBadgeIds:earned);
      await _storage.saveUser(updated);
      state = state.copyWith(user:updated, newlyUnlockedBadgeIds:newBadges);
    }
  }

  void clearNewBadges() => state = state.copyWith(newlyUnlockedBadgeIds:[]);
  Future<void> updateDailyGoal(int minutes) async {
    final user = state.user; if (user == null) return;
    final updated = user.copyWith(dailyGoalMinutes:minutes);
    await _storage.saveUser(updated); await _storage.setDailyGoalMinutes(minutes);
    state = state.copyWith(user:updated);
  }
  Future<void> updateName(String name) async {
    final user = state.user; if (user == null) return;
    final updated = user.copyWith(name:name);
    await _storage.saveUser(updated); state = state.copyWith(user:updated);
  }
  int _daysBetween(DateTime from, DateTime to) {
    final f=DateTime(from.year,from.month,from.day);
    final t=DateTime(to.year,to.month,to.day);
    return t.difference(f).inDays.abs();
  }
}

final userProvider = StateNotifierProvider<UserNotifier,UserState>((ref) =>
    UserNotifier(ref.read(storageServiceProvider)));
