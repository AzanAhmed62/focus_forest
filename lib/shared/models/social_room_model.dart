import 'dart:math';

enum RoomChallengeType { totalMinutes, totalSessions, streak, dailyMinutes }
enum RoomStatus { active, completed, expired }

class RoomMember {
  final String id, name, avatarEmoji;
  final int progressMinutes, progressSessions, streak;
  final bool isCurrentUser;
  const RoomMember({required this.id,required this.name,required this.avatarEmoji,
    required this.progressMinutes,required this.progressSessions,required this.streak,
    this.isCurrentUser=false});
  double progressFor(RoomChallengeType type,int target){
    switch(type){
      case RoomChallengeType.totalMinutes:case RoomChallengeType.dailyMinutes:
        return (progressMinutes/target).clamp(0.0,1.0);
      case RoomChallengeType.totalSessions:return (progressSessions/target).clamp(0.0,1.0);
      case RoomChallengeType.streak:return (streak/target).clamp(0.0,1.0);
    }
  }
  Map<String,dynamic> toJson()=>{'id':id,'name':name,'avatarEmoji':avatarEmoji,
    'progressMinutes':progressMinutes,'progressSessions':progressSessions,
    'streak':streak,'isCurrentUser':isCurrentUser};
  factory RoomMember.fromJson(Map<String,dynamic> j)=>RoomMember(
    id:j['id'] as String,name:j['name'] as String,avatarEmoji:j['avatarEmoji'] as String,
    progressMinutes:j['progressMinutes'] as int? ??0,progressSessions:j['progressSessions'] as int? ??0,
    streak:j['streak'] as int? ??0,isCurrentUser:j['isCurrentUser'] as bool? ??false);
}

class SocialRoom {
  final String id, code, name, emoji;
  final RoomChallengeType challengeType;
  final int targetValue, durationDays, pointsReward;
  final List<RoomMember> members;
  final DateTime createdAt, expiresAt;
  final RoomStatus status;
  const SocialRoom({required this.id,required this.code,required this.name,required this.emoji,
    required this.challengeType,required this.targetValue,required this.durationDays,
    required this.members,required this.createdAt,required this.expiresAt,
    this.status=RoomStatus.active,required this.pointsReward});
  bool get isExpired=>DateTime.now().isAfter(expiresAt);
  int get daysRemaining=>expiresAt.difference(DateTime.now()).inDays.clamp(0,durationDays);
  String get challengeLabel{
    switch(challengeType){
      case RoomChallengeType.totalMinutes:return 'Focus \$targetValue minutes total';
      case RoomChallengeType.totalSessions:return 'Complete \$targetValue sessions';
      case RoomChallengeType.streak:return 'Maintain a \$targetValue-day streak';
      case RoomChallengeType.dailyMinutes:return 'Focus \$targetValue min every day';
    }
  }
  SocialRoom copyWith({List<RoomMember>? members,RoomStatus? status})=>SocialRoom(
    id:id,code:code,name:name,emoji:emoji,challengeType:challengeType,targetValue:targetValue,
    durationDays:durationDays,members:members??this.members,createdAt:createdAt,
    expiresAt:expiresAt,status:status??this.status,pointsReward:pointsReward);
  Map<String,dynamic> toJson()=>{'id':id,'code':code,'name':name,'emoji':emoji,
    'challengeType':challengeType.name,'targetValue':targetValue,'durationDays':durationDays,
    'members':members.map((m)=>m.toJson()).toList(),'createdAt':createdAt.toIso8601String(),
    'expiresAt':expiresAt.toIso8601String(),'status':status.name,'pointsReward':pointsReward};
  factory SocialRoom.fromJson(Map<String,dynamic> j)=>SocialRoom(
    id:j['id'] as String,code:j['code'] as String,name:j['name'] as String,emoji:j['emoji'] as String,
    challengeType:RoomChallengeType.values.firstWhere((e)=>e.name==j['challengeType'],orElse:()=>RoomChallengeType.totalMinutes),
    targetValue:j['targetValue'] as int,durationDays:j['durationDays'] as int,
    members:(j['members'] as List).map((e)=>RoomMember.fromJson(e as Map<String,dynamic>)).toList(),
    createdAt:DateTime.parse(j['createdAt'] as String),expiresAt:DateTime.parse(j['expiresAt'] as String),
    status:RoomStatus.values.firstWhere((e)=>e.name==j['status'],orElse:()=>RoomStatus.active),
    pointsReward:j['pointsReward'] as int? ??500);
  static String generateCode(){
    const chars='ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rng=Random();
    return List.generate(6,(_)=>chars[rng.nextInt(chars.length)]).join();
  }
}
