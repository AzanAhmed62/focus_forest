
enum WeeklyChallengeStatus { active, completed, failed }

class WeeklyChallengeModel {
  final String id, title, description, icon;
  final int targetMinutes, targetSessions, targetStreakDays, pointsReward;
  final WeeklyChallengeStatus status;
  final int progressMinutes, progressSessions, progressStreakDays;
  final DateTime weekStartDate, weekEndDate;

  const WeeklyChallengeModel({required this.id,required this.title,required this.description,
    required this.icon,this.targetMinutes=0,this.targetSessions=0,this.targetStreakDays=0,
    required this.pointsReward,this.status=WeeklyChallengeStatus.active,
    this.progressMinutes=0,this.progressSessions=0,this.progressStreakDays=0,
    required this.weekStartDate,required this.weekEndDate});

  bool get isCompleted=>status==WeeklyChallengeStatus.completed;

  double get progress {
    if(targetMinutes>0) return (progressMinutes/targetMinutes).clamp(0.0,1.0);
    if(targetSessions>0) return (progressSessions/targetSessions).clamp(0.0,1.0);
    if(targetStreakDays>0) return (progressStreakDays/targetStreakDays).clamp(0.0,1.0);
    return 0;
  }

  String get progressLabel {
    if(targetMinutes>0) return '\$progressMinutes / \$targetMinutes min';
    if(targetSessions>0) return '\$progressSessions / \$targetSessions sessions';
    if(targetStreakDays>0) return '\$progressStreakDays / \$targetStreakDays days';
    return '';
  }

  WeeklyChallengeModel copyWith({WeeklyChallengeStatus? status,int? progressMinutes,
    int? progressSessions,int? progressStreakDays})=>WeeklyChallengeModel(
    id:id,title:title,description:description,icon:icon,
    targetMinutes:targetMinutes,targetSessions:targetSessions,targetStreakDays:targetStreakDays,
    pointsReward:pointsReward,status:status??this.status,
    progressMinutes:progressMinutes??this.progressMinutes,
    progressSessions:progressSessions??this.progressSessions,
    progressStreakDays:progressStreakDays??this.progressStreakDays,
    weekStartDate:weekStartDate,weekEndDate:weekEndDate);

  Map<String,dynamic> toJson()=>{'id':id,'title':title,'description':description,'icon':icon,
    'targetMinutes':targetMinutes,'targetSessions':targetSessions,'targetStreakDays':targetStreakDays,
    'pointsReward':pointsReward,'status':status.name,'progressMinutes':progressMinutes,
    'progressSessions':progressSessions,'progressStreakDays':progressStreakDays,
    'weekStartDate':weekStartDate.toIso8601String(),'weekEndDate':weekEndDate.toIso8601String()};

  factory WeeklyChallengeModel.fromJson(Map<String,dynamic> j)=>WeeklyChallengeModel(
    id:j['id'] as String,title:j['title'] as String,description:j['description'] as String,icon:j['icon'] as String,
    targetMinutes:j['targetMinutes'] as int? ??0,targetSessions:j['targetSessions'] as int? ??0,
    targetStreakDays:j['targetStreakDays'] as int? ??0,pointsReward:j['pointsReward'] as int? ??500,
    status:WeeklyChallengeStatus.values.firstWhere((e)=>e.name==j['status'],orElse:()=>WeeklyChallengeStatus.active),
    progressMinutes:j['progressMinutes'] as int? ??0,progressSessions:j['progressSessions'] as int? ??0,
    progressStreakDays:j['progressStreakDays'] as int? ??0,
    weekStartDate:DateTime.parse(j['weekStartDate'] as String),weekEndDate:DateTime.parse(j['weekEndDate'] as String));
}
