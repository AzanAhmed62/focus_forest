import 'package:flutter/material.dart';

class AppColors {
  AppColors._();
  static const primary       = Color(0xFF2E7D52);
  static const primaryLight  = Color(0xFF60AD7A);
  static const primaryDark   = Color(0xFF005229);
  static const accent        = Color(0xFF00BFA5);
  static const gold          = Color(0xFFFFB300);
  static const goldLight     = Color(0xFFFFE57F);
  static const success       = Color(0xFF43A047);
  static const warning       = Color(0xFFFB8C00);
  static const error         = Color(0xFFE53935);
  static const info          = Color(0xFF1E88E5);
  static const streakFire    = Color(0xFFFF6D00);
  static const streakActive  = Color(0xFF66BB6A);
  static const surfaceLight  = Color(0xFFF8FBF8);
  static const surfaceDark   = Color(0xFF0F1A14);
  static const cardDark      = Color(0xFF1B2E22);
}

class AppSpacing {
  AppSpacing._();
  static const double xs  = 4;
  static const double sm  = 8;
  static const double md  = 16;
  static const double lg  = 24;
  static const double xl  = 32;
  static const double xxl = 48;
}

class AppRadius {
  AppRadius._();
  static const double sm   = 8;
  static const double md   = 12;
  static const double lg   = 20;
  static const double xl   = 28;
  static const double full = 999;
}

class SessionDurations {
  SessionDurations._();
  static const List<int> quickPick = [5, 10, 15, 25, 30, 45, 50, 60, 90];
}

class AppPoints {
  AppPoints._();
  static int forSession(int minutes) {
    if (minutes >= 90) return 400;
    if (minutes >= 50) return 300;
    if (minutes >= 25) return 150;
    if (minutes >= 10) return 75;
    return 40;
  }
  static const int streakBonus         = 50;
  static const int dailyChallengeBonus = 250;
  static int xpForLevel(int level) => level * 500;
}

class StorageKeys {
  StorageKeys._();
  static const String userData             = 'user_data_v1';
  static const String sessions             = 'sessions_v1';
  static const String challenges           = 'challenges_v1';
  static const String onboardingDone       = 'onboarding_complete';
  static const String dailyStatsPrefix     = 'daily_stats_';
  static const String notificationsEnabled = 'notifs_enabled';
  static const String dailyGoalMinutes     = 'daily_goal_minutes';
  static const String shopData             = 'shop_state_v1';
  static const String weeklyChallenge      = 'weekly_challenge_v1';
}

class ChallengeTemplates {
  ChallengeTemplates._();
  static const List<Map<String, dynamic>> templates = [
    {
      'id': 'morning_nophone',
      'title': 'Morning Clarity',
      'description': 'Complete a 25-min focus session before noon.',
      'icon': '🌅',
      'targetMinutes': 25,
      'points': 200,
    },
    {
      'id': 'work_block',
      'title': 'Deep Work Block',
      'description': 'Complete 3 Pomodoro sessions (25 min each) today.',
      'icon': '💼',
      'targetSessions': 3,
      'targetMinutes': 25,
      'points': 350,
    },
    {
      'id': 'evening_wind',
      'title': 'Evening Wind-Down',
      'description': 'Complete a 50-min focused session after 5pm.',
      'icon': '🌙',
      'targetMinutes': 50,
      'points': 300,
    },
    {
      'id': 'quick_boost',
      'title': 'Quick Boost',
      'description': 'Stay focused for 10 minutes without leaving the app.',
      'icon': '⚡',
      'targetMinutes': 10,
      'points': 100,
    },
  ];
}

class BadgeDefinitions {
  BadgeDefinitions._();
  static const List<Map<String, dynamic>> all = [
    {'id':'first_session','name':'First Step','description':'Complete your very first focus session.','icon':'🌱','color':0xFF66BB6A},
    {'id':'streak_3','name':'On a Roll','description':'Maintain a 3-day streak.','icon':'🔥','color':0xFFFF7043},
    {'id':'streak_7','name':'Week Warrior','description':'Maintain a 7-day streak.','icon':'⚔️','color':0xFFFFB300},
    {'id':'streak_30','name':'Monthly Master','description':'30 days of consistent focus.','icon':'👑','color':0xFFAB47BC},
    {'id':'sessions_10','name':'Focused Ten','description':'Complete 10 focus sessions total.','icon':'🎯','color':0xFF42A5F5},
    {'id':'sessions_50','name':'Half Century','description':'Complete 50 focus sessions total.','icon':'💎','color':0xFF26C6DA},
    {'id':'hours_10','name':'Time Investor','description':'Accumulate 10 hours of focus time.','icon':'⏰','color':0xFF8D6E63},
    {'id':'challenges_5','name':'Challenge Accepted','description':'Complete 5 daily challenges.','icon':'🏆','color':0xFFFFB300},
    {'id':'level_5','name':'Rising Star','description':'Reach Level 5.','icon':'⭐','color':0xFFFDD835},
    {'id':'deep_work','name':'Deep Worker','description':'Complete a 50-minute session without interruption.','icon':'🧠','color':0xFF5C6BC0},
  ];
}
