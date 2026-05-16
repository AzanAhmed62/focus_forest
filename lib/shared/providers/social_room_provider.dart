
import 'dart:convert';
import 'package:digital_wellness_challenger/shared/models/shop_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/social_room_model.dart';
import '../services/storage_service.dart';
import 'user_provider.dart';
import 'shop_provider.dart';
import '../../core/constants/avatar_constants.dart';

const _kRoomsKey='social_rooms_v1';

class SocialRoomState {
  final List<SocialRoom> rooms;
  final bool isLoading;
  final String? errorMessage;
  const SocialRoomState({this.rooms=const[],this.isLoading=false,this.errorMessage});
  List<SocialRoom> get activeRooms=>rooms.where((r)=>r.status==RoomStatus.active&&!r.isExpired).toList();
  SocialRoomState copyWith({List<SocialRoom>? rooms,bool? isLoading,String? errorMessage})=>
    SocialRoomState(rooms:rooms??this.rooms,isLoading:isLoading??this.isLoading,errorMessage:errorMessage);
}

class SocialRoomNotifier extends StateNotifier<SocialRoomState> {
  final StorageService _storage; final UserState _userState; final ShopState _shopState;
  SocialRoomNotifier(this._storage,this._userState,this._shopState):super(const SocialRoomState()){_load();}

  void _load(){
    final raw=_storage.prefs.getString(_kRoomsKey);
    if(raw!=null){try{
      final list=jsonDecode(raw) as List;
      state=state.copyWith(rooms:list.map((e)=>SocialRoom.fromJson(e as Map<String,dynamic>)).toList());
    }catch(_){}}
  }
  Future<void> _persist()=>_storage.prefs.setString(_kRoomsKey,
      jsonEncode(state.rooms.map((r)=>r.toJson()).toList()));

  RoomMember _selfMember(){
    final user=_userState.user!;
    final emoji=AvatarDefinitions.byId(_shopState.activeAvatarId)['emoji'] as String;
    return RoomMember(id:user.id,name:user.name,avatarEmoji:emoji,
        progressMinutes:user.totalFocusMinutes,progressSessions:user.totalSessionsCompleted,
        streak:user.currentStreak,isCurrentUser:true);
  }

  List<RoomMember> _bots(RoomChallengeType type,int target){
    final bots=[('b1','Alex R.','🌿'),('b2','Mia S.','🌸'),('b3','Kai T.','⚡')];
    return bots.map((b){
      final partial=(target*0.3+target*0.4*(bots.indexOf(b)/bots.length)).round();
      return RoomMember(id:b.$1,name:b.$2,avatarEmoji:b.$3,
          progressMinutes:type==RoomChallengeType.totalMinutes?partial:partial*25,
          progressSessions:type==RoomChallengeType.totalSessions?partial:0,
          streak:type==RoomChallengeType.streak?partial:0);
    }).toList();
  }

  Future<SocialRoom> createRoom({required String name,required String emoji,
      required RoomChallengeType challengeType,required int targetValue,required int durationDays}) async {
    final now=DateTime.now();
    final room=SocialRoom(id:'${now.millisecondsSinceEpoch}',code:SocialRoom.generateCode(),
        name:name,emoji:emoji,challengeType:challengeType,targetValue:targetValue,
        durationDays:durationDays,members:[_selfMember(),..._bots(challengeType,targetValue)],
        createdAt:now,expiresAt:now.add(Duration(days:durationDays)),
        pointsReward:targetValue*3);
    state=state.copyWith(rooms:[room,...state.rooms]); await _persist(); return room;
  }

  Future<SocialRoom?> joinByCode(String code) async {
    final upper=code.toUpperCase().trim();
    if(upper.length!=6){state=state.copyWith(errorMessage:'Invalid room code (6 chars needed)');return null;}
    if(state.rooms.any((r)=>r.code==upper)){state=state.copyWith(errorMessage:'Already in this room!');return null;}
    final now=DateTime.now();
    final room=SocialRoom(id:'remote_$upper',code:upper,name:'Focus Squad',emoji:'🏆',
        challengeType:RoomChallengeType.totalMinutes,targetValue:120,durationDays:7,
        members:[_selfMember(),..._bots(RoomChallengeType.totalMinutes,120)],
        createdAt:now.subtract(const Duration(hours:6)),expiresAt:now.add(const Duration(days:6,hours:18)),
        pointsReward:400);
    state=state.copyWith(rooms:[room,...state.rooms],errorMessage:null);
    await _persist(); return room;
  }

  Future<void> recordSessionProgress({required int minutes,required int currentStreak}) async {
    final updated=state.rooms.map((room){
      if(room.status!=RoomStatus.active||room.isExpired)return room;
      return room.copyWith(members:room.members.map((m){
        if(!m.isCurrentUser)return RoomMember(id:m.id,name:m.name,avatarEmoji:m.avatarEmoji,
            progressMinutes:m.progressMinutes+minutes~/3,progressSessions:m.progressSessions,streak:m.streak);
        return RoomMember(id:m.id,name:m.name,avatarEmoji:m.avatarEmoji,
            progressMinutes:m.progressMinutes+minutes,progressSessions:m.progressSessions+1,
            streak:currentStreak,isCurrentUser:true);
      }).toList());
    }).toList();
    state=state.copyWith(rooms:updated); await _persist();
  }

  Future<void> leaveRoom(String id) async {
    state=state.copyWith(rooms:state.rooms.where((r)=>r.id!=id).toList()); await _persist();
  }
  void clearError()=>state=state.copyWith(errorMessage:null);
}

final socialRoomProvider=StateNotifierProvider<SocialRoomNotifier,SocialRoomState>((ref)=>
    SocialRoomNotifier(ref.read(storageServiceProvider),ref.watch(userProvider),ref.watch(shopProvider)));
