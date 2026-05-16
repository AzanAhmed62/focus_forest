
enum SessionType { shortBreak, pomodoro, deepWork, custom }

extension SessionTypeX on SessionType {
  String get label=>const{'shortBreak':'Short Break','pomodoro':'Pomodoro','deepWork':'Deep Work','custom':'Custom'}[name]!;
  int get defaultMinutes=>const{'shortBreak':5,'pomodoro':25,'deepWork':50,'custom':30}[name]!;
  String get emoji=>const{'shortBreak':'☕','pomodoro':'🍅','deepWork':'🧠','custom':'⚙️'}[name]!;
}

enum SessionStatus { active, paused, completed, aborted }

class FocusSessionModel {
  final String id;
  final SessionType type;
  final int durationMinutes;
  final SessionStatus status;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int pointsEarned;

  const FocusSessionModel({required this.id,required this.type,required this.durationMinutes,
    required this.status,required this.startedAt,this.endedAt,this.pointsEarned=0});

  bool get isCompleted=>status==SessionStatus.completed;
  bool get wasAborted=>status==SessionStatus.aborted;

  Map<String,dynamic> toJson()=>{'id':id,'type':type.name,'durationMinutes':durationMinutes,
    'status':status.name,'startedAt':startedAt.toIso8601String(),
    'endedAt':endedAt?.toIso8601String(),'pointsEarned':pointsEarned};

  factory FocusSessionModel.fromJson(Map<String,dynamic> j)=>FocusSessionModel(
    id:j['id'] as String,
    type:SessionType.values.firstWhere((e)=>e.name==j['type'],orElse:()=>SessionType.pomodoro),
    durationMinutes:j['durationMinutes'] as int,
    status:SessionStatus.values.firstWhere((e)=>e.name==j['status'],orElse:()=>SessionStatus.completed),
    startedAt:DateTime.parse(j['startedAt'] as String),
    endedAt:j['endedAt']!=null?DateTime.parse(j['endedAt'] as String):null,
    pointsEarned:j['pointsEarned'] as int? ??0);
}
