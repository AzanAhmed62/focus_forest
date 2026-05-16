import 'dart:convert';

class UserModel {
  final String id, name;
  final int level, xp, totalPoints, currentStreak, longestStreak;
  final int totalFocusMinutes, totalSessionsCompleted, totalChallengesCompleted;
  final List<String> earnedBadgeIds;
  final DateTime joinedAt;
  final DateTime? lastActiveDate;
  final bool isOnboardingComplete;
  final int dailyGoalMinutes;

  const UserModel({required this.id,required this.name,this.level=1,this.xp=0,
    this.totalPoints=0,this.currentStreak=0,this.longestStreak=0,
    this.totalFocusMinutes=0,this.totalSessionsCompleted=0,
    this.totalChallengesCompleted=0,this.earnedBadgeIds=const[],
    required this.joinedAt,this.lastActiveDate,this.isOnboardingComplete=false,
    this.dailyGoalMinutes=60});

  int get xpForNextLevel => level * 500;
  double get levelProgress => (xp / xpForNextLevel).clamp(0.0, 1.0);

  UserModel copyWith({String? id,String? name,int? level,int? xp,int? totalPoints,
    int? currentStreak,int? longestStreak,int? totalFocusMinutes,
    int? totalSessionsCompleted,int? totalChallengesCompleted,
    List<String>? earnedBadgeIds,DateTime? joinedAt,DateTime? lastActiveDate,
    bool? isOnboardingComplete,int? dailyGoalMinutes})=>UserModel(
    id:id??this.id,name:name??this.name,level:level??this.level,xp:xp??this.xp,
    totalPoints:totalPoints??this.totalPoints,currentStreak:currentStreak??this.currentStreak,
    longestStreak:longestStreak??this.longestStreak,totalFocusMinutes:totalFocusMinutes??this.totalFocusMinutes,
    totalSessionsCompleted:totalSessionsCompleted??this.totalSessionsCompleted,
    totalChallengesCompleted:totalChallengesCompleted??this.totalChallengesCompleted,
    earnedBadgeIds:earnedBadgeIds??this.earnedBadgeIds,joinedAt:joinedAt??this.joinedAt,
    lastActiveDate:lastActiveDate??this.lastActiveDate,
    isOnboardingComplete:isOnboardingComplete??this.isOnboardingComplete,
    dailyGoalMinutes:dailyGoalMinutes??this.dailyGoalMinutes);

  Map<String,dynamic> toJson()=>{'id':id,'name':name,'level':level,'xp':xp,
    'totalPoints':totalPoints,'currentStreak':currentStreak,'longestStreak':longestStreak,
    'totalFocusMinutes':totalFocusMinutes,'totalSessionsCompleted':totalSessionsCompleted,
    'totalChallengesCompleted':totalChallengesCompleted,'earnedBadgeIds':earnedBadgeIds,
    'joinedAt':joinedAt.toIso8601String(),'lastActiveDate':lastActiveDate?.toIso8601String(),
    'isOnboardingComplete':isOnboardingComplete,'dailyGoalMinutes':dailyGoalMinutes};

  factory UserModel.fromJson(Map<String,dynamic> j)=>UserModel(
    id:j['id'] as String,name:j['name'] as String,
    level:j['level'] as int? ??1,xp:j['xp'] as int? ??0,
    totalPoints:j['totalPoints'] as int? ??0,currentStreak:j['currentStreak'] as int? ??0,
    longestStreak:j['longestStreak'] as int? ??0,
    totalFocusMinutes:j['totalFocusMinutes'] as int? ??0,
    totalSessionsCompleted:j['totalSessionsCompleted'] as int? ??0,
    totalChallengesCompleted:j['totalChallengesCompleted'] as int? ??0,
    earnedBadgeIds:List<String>.from(j['earnedBadgeIds'] as List? ??[]),
    joinedAt:DateTime.parse(j['joinedAt'] as String),
    lastActiveDate:j['lastActiveDate']!=null?DateTime.parse(j['lastActiveDate'] as String):null,
    isOnboardingComplete:j['isOnboardingComplete'] as bool? ??false,
    dailyGoalMinutes:j['dailyGoalMinutes'] as int? ??60);

  String toJsonString()=>jsonEncode(toJson());
  factory UserModel.fromJsonString(String s)=>UserModel.fromJson(jsonDecode(s) as Map<String,dynamic>);
  factory UserModel.newUser({required String name})=>UserModel(
    id:DateTime.now().millisecondsSinceEpoch.toString(),name:name,joinedAt:DateTime.now());
}
