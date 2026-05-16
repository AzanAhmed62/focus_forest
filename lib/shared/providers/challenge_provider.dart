
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/challenge_model.dart';
import '../services/storage_service.dart';
import 'user_provider.dart';
import '../../core/constants/app_constants.dart';

class ChallengeState {
  final List<ChallengeModel> todaysChallenges;
  final bool isLoading;
  const ChallengeState({this.todaysChallenges=const[],this.isLoading=true});
  List<ChallengeModel> get completedChallenges=>todaysChallenges.where((c)=>c.isCompleted).toList();
  int get completedCount=>completedChallenges.length;
  ChallengeState copyWith({List<ChallengeModel>? todaysChallenges,bool? isLoading})=>
    ChallengeState(todaysChallenges:todaysChallenges??this.todaysChallenges,isLoading:isLoading??this.isLoading);
}

class ChallengeNotifier extends StateNotifier<ChallengeState> {
  final StorageService _storage; final UserNotifier _userNotifier;
  ChallengeNotifier(this._storage,this._userNotifier):super(const ChallengeState()){_loadOrGenerate();}

  String _todayKey(){final n=DateTime.now();return '${n.year}-${n.month.toString().padLeft(2,'0')}-${n.day.toString().padLeft(2,'0')}';}

  Future<void> _loadOrGenerate() async {
    final all=_storage.loadChallenges(); final today=_todayKey();
    final todays=all.where((c)=>'${c.createdAt.year}-${c.createdAt.month.toString().padLeft(2,'0')}-${c.createdAt.day.toString().padLeft(2,'0')}'==today).toList();
    if(todays.isEmpty){
      final now=DateTime.now();
      final generated=ChallengeTemplates.templates.map((t)=>ChallengeModel(
        id:'${t['id']}_${now.millisecondsSinceEpoch}',templateId:t['id'] as String,
        title:t['title'] as String,description:t['description'] as String,icon:t['icon'] as String,
        targetMinutes:(t['targetMinutes'] as int? )??25,
        targetSessions:(t['targetSessions'] as int? )??1,
        pointsReward:(t['points'] as int? )??100,createdAt:now)).toList();
      await _storage.saveChallenges([...all,...generated]);
      state=ChallengeState(todaysChallenges:generated,isLoading:false);
    } else {
      state=ChallengeState(todaysChallenges:todays,isLoading:false);
    }
  }

  Future<void> recordFocusSessionCompleted(int minutes) async {
    final updated=state.todaysChallenges.map((c){
      if(c.status==ChallengeStatus.completed||c.status==ChallengeStatus.failed)return c;
      final newMins=c.progressMinutes+minutes; final newSess=c.progressSessions+1;
      final done=c.isSessionBased?(newSess>=c.targetSessions):(newMins>=c.targetMinutes);
      final newStatus=done?ChallengeStatus.completed:ChallengeStatus.active;
      if(done&&c.status!=ChallengeStatus.completed){
        _userNotifier.awardPoints(c.pointsReward);
        _userNotifier.recordChallengeCompleted();
      }
      return c.copyWith(status:newStatus,progressMinutes:newMins,progressSessions:newSess,
          completedAt:done?DateTime.now():null);
    }).toList();
    state=state.copyWith(todaysChallenges:updated);
    await _persistToday(updated);
  }

  Future<void> _persistToday(List<ChallengeModel> todays) async {
    final all=_storage.loadChallenges(); final todayKey=_todayKey();
    final others=all.where((c)=>'${c.createdAt.year}-${c.createdAt.month.toString().padLeft(2,'0')}-${c.createdAt.day.toString().padLeft(2,'0')}'!=todayKey).toList();
    await _storage.saveChallenges([...others,...todays]);
  }

  Future<void> refresh()=>_loadOrGenerate();
}

final challengeProvider=StateNotifierProvider<ChallengeNotifier,ChallengeState>((ref)=>
    ChallengeNotifier(ref.read(storageServiceProvider),ref.read(userProvider.notifier)));
