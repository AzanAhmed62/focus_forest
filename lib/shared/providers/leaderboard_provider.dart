
import 'package:digital_wellness_challenger/shared/models/shop_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/leaderboard_model.dart';
import 'user_provider.dart';
import 'shop_provider.dart';
import '../../core/constants/avatar_constants.dart';

List<LeaderboardEntry> _seedFriends()=>const[
  LeaderboardEntry(id:'alice',name:'Alice K.',avatarEmoji:'🌸',totalPoints:4200,currentStreak:12,totalFocusMinutes:1440,level:8),
  LeaderboardEntry(id:'omar',name:'Omar F.',avatarEmoji:'🌵',totalPoints:3800,currentStreak:9,totalFocusMinutes:1200,level:7),
  LeaderboardEntry(id:'priya',name:'Priya S.',avatarEmoji:'🌻',totalPoints:3100,currentStreak:21,totalFocusMinutes:980,level:6),
  LeaderboardEntry(id:'lena',name:'Lena M.',avatarEmoji:'🍄',totalPoints:2600,currentStreak:5,totalFocusMinutes:820,level:5),
  LeaderboardEntry(id:'james',name:'James T.',avatarEmoji:'🌿',totalPoints:1900,currentStreak:3,totalFocusMinutes:600,level:4),
  LeaderboardEntry(id:'nour',name:'Nour A.',avatarEmoji:'🌱',totalPoints:1200,currentStreak:2,totalFocusMinutes:390,level:3),
];

class LeaderboardState {
  final List<LeaderboardEntry> entries;
  final LeaderboardSort sortBy;
  final bool isLoading;
  const LeaderboardState({this.entries=const[],this.sortBy=LeaderboardSort.points,this.isLoading=true});
  List<LeaderboardEntry> get sorted{
    final list=[...entries];
    switch(sortBy){
      case LeaderboardSort.points:list.sort((a,b)=>b.totalPoints.compareTo(a.totalPoints));
      case LeaderboardSort.streak:list.sort((a,b)=>b.currentStreak.compareTo(a.currentStreak));
      case LeaderboardSort.focusTime:list.sort((a,b)=>b.totalFocusMinutes.compareTo(a.totalFocusMinutes));
    }
    return list;
  }
  int get currentUserRank=>sorted.indexWhere((e)=>e.isCurrentUser)+1;
  LeaderboardState copyWith({List<LeaderboardEntry>? entries,LeaderboardSort? sortBy,bool? isLoading})=>
    LeaderboardState(entries:entries??this.entries,sortBy:sortBy??this.sortBy,isLoading:isLoading??this.isLoading);
}

class LeaderboardNotifier extends StateNotifier<LeaderboardState> {
  final UserState _userState; final ShopState _shopState;
  LeaderboardNotifier(this._userState,this._shopState):super(const LeaderboardState()){_build();}
  void _build(){
    final user=_userState.user;
    final emoji=AvatarDefinitions.byId(_shopState.activeAvatarId)['emoji'] as String;
    final userEntry=user==null?null:LeaderboardEntry(id:user.id,name:user.name,avatarEmoji:emoji,
        totalPoints:user.totalPoints,currentStreak:user.currentStreak,
        totalFocusMinutes:user.totalFocusMinutes,level:user.level,isCurrentUser:true);
    state=LeaderboardState(entries:[..._seedFriends(),if(userEntry!=null)userEntry],isLoading:false);
  }
  void setSort(LeaderboardSort s)=>state=state.copyWith(sortBy:s);
  void refresh()=>_build();
}

final leaderboardProvider=StateNotifierProvider<LeaderboardNotifier,LeaderboardState>((ref)=>
    LeaderboardNotifier(ref.watch(userProvider),ref.watch(shopProvider)));
