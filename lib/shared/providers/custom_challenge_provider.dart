
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/challenge_model.dart';
import '../services/storage_service.dart';
import 'user_provider.dart';

const _kKey='custom_challenges_v1';

class CustomChallengeNotifier extends StateNotifier<List<ChallengeModel>> {
  final StorageService _storage; final UserNotifier _userNotifier;
  CustomChallengeNotifier(this._storage,this._userNotifier):super([]){_load();}
  void _load(){
    final raw=_storage.prefs.getString(_kKey);
    if(raw!=null){try{state=(jsonDecode(raw) as List)
        .map((e)=>ChallengeModel.fromJson(e as Map<String,dynamic>)).toList();}catch(_){}}
  }
  Future<void> _persist()=>_storage.prefs.setString(_kKey,jsonEncode(state.map((c)=>c.toJson()).toList()));
  Future<ChallengeModel> createCustomChallenge({required String title,required String description,
      required String icon,required int targetMinutes,required int targetSessions,required int pointsReward}) async {
    final now=DateTime.now();
    final c=ChallengeModel(id:'custom_${now.millisecondsSinceEpoch}',templateId:'custom',
        title:title,description:description,icon:icon,targetMinutes:targetMinutes,
        targetSessions:targetSessions,pointsReward:pointsReward,createdAt:now);
    state=[c,...state]; await _persist(); return c;
  }
  Future<void> recordProgress(String id,int minutes) async {
    state=state.map((c){
      if(c.id!=id||c.isCompleted)return c;
      final nm=c.progressMinutes+minutes, ns=c.progressSessions+1;
      final done=c.targetSessions>1?(ns>=c.targetSessions):(nm>=c.targetMinutes);
      if(done)_userNotifier.awardPoints(c.pointsReward);
      return c.copyWith(status:done?ChallengeStatus.completed:ChallengeStatus.active,
          progressMinutes:nm,progressSessions:ns,completedAt:done?DateTime.now():null);
    }).toList();
    await _persist();
  }
  Future<void> deleteChallenge(String id) async {
    state=state.where((c)=>c.id!=id).toList(); await _persist();
  }
}

final customChallengeProvider=StateNotifierProvider<CustomChallengeNotifier,List<ChallengeModel>>((ref)=>
    CustomChallengeNotifier(ref.read(storageServiceProvider),ref.read(userProvider.notifier)));
