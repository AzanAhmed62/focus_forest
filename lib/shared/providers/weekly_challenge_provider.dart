
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/weekly_challenge_model.dart';
import '../services/storage_service.dart';
import 'user_provider.dart';

const _kKey='weekly_challenge_v1';

final _templates=[
  (title:'Focus Marathon',   icon:'🏃',desc:'Accumulate 3 hours of focus this week.',     targetMins:180,targetSes:0,targetStr:0,pts:800),
  (title:'Consistency King', icon:'👑',desc:'Maintain a 5-day streak this week.',          targetMins:0,  targetSes:0,targetStr:5,pts:700),
  (title:'Session Sprint',   icon:'⚡',desc:'Complete 10 focus sessions this week.',       targetMins:0,  targetSes:10,targetStr:0,pts:600),
  (title:'Deep Diver',       icon:'🧠',desc:'Accumulate 5 hours of focused work.',         targetMins:300,targetSes:0,targetStr:0,pts:1000),
  (title:'Daily Warrior',    icon:'⚔️',desc:'Focus every single day this week.',           targetMins:0,  targetSes:0,targetStr:7,pts:900),
];

extension _WeekX on DateTime {
  int get weekOfYear=>((difference(DateTime(year,1,1)).inDays)/7).ceil();
}

class WeeklyChallengeNotifier extends StateNotifier<WeeklyChallengeModel?> {
  final StorageService _storage; final UserNotifier _userNotifier;
  WeeklyChallengeNotifier(this._storage,this._userNotifier):super(null){_loadOrGenerate();}

  void _loadOrGenerate(){
    final raw=_storage.prefs.getString(_kKey);
    if(raw!=null){try{
      final wc=WeeklyChallengeModel.fromJson(jsonDecode(raw) as Map<String,dynamic>);
      if(DateTime.now().isBefore(wc.weekEndDate)){state=wc;return;}
    }catch(_){}}
    final now=DateTime.now();
    final weekStart=now.subtract(Duration(days:now.weekday-1));
    final weekEnd=weekStart.add(const Duration(days:7));
    final t=_templates[now.weekOfYear%_templates.length];
    state=WeeklyChallengeModel(id:'weekly_${now.weekOfYear}_${now.year}',title:t.title,
        description:t.desc,icon:t.icon,targetMinutes:t.targetMins,targetSessions:t.targetSes,
        targetStreakDays:t.targetStr,pointsReward:t.pts,weekStartDate:weekStart,weekEndDate:weekEnd);
    _persist();
  }

  Future<void> recordProgress({int minutes=0,int sessions=0,int streakDays=0}) async {
    final wc=state; if(wc==null||wc.isCompleted)return;
    final nm=wc.progressMinutes+minutes, ns=wc.progressSessions+sessions;
    final nst=streakDays>0?streakDays:wc.progressStreakDays;
    bool done=false;
    if(wc.targetMinutes>0&&nm>=wc.targetMinutes)done=true;
    if(wc.targetSessions>0&&ns>=wc.targetSessions)done=true;
    if(wc.targetStreakDays>0&&nst>=wc.targetStreakDays)done=true;
    state=wc.copyWith(progressMinutes:nm,progressSessions:ns,progressStreakDays:nst,
        status:done?WeeklyChallengeStatus.completed:WeeklyChallengeStatus.active);
    _persist();
    if(done)await _userNotifier.awardPoints(wc.pointsReward);
  }

  void _persist(){if(state!=null)_storage.prefs.setString(_kKey,jsonEncode(state!.toJson()));}
}

final weeklyChallengeProvider=StateNotifierProvider<WeeklyChallengeNotifier,WeeklyChallengeModel?>((ref)=>
    WeeklyChallengeNotifier(ref.read(storageServiceProvider),ref.read(userProvider.notifier)));
