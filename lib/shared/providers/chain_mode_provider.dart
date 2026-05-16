
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/notification_service.dart';
import 'user_provider.dart';
import '../../core/constants/app_constants.dart';

enum ChainPhase { idle, focusing, shortBreak, longBreak, complete }

class ChainModeState {
  final ChainPhase phase;
  final int totalPomodoros, completedPomodoros, remainingSeconds, totalPointsEarned;
  final bool isRunning;
  static const int pomodoroMinutes=25, shortBreakMinutes=5, longBreakMinutes=15, pomodorosBeforeLongBreak=4;
  const ChainModeState({this.phase=ChainPhase.idle,this.totalPomodoros=4,
    this.completedPomodoros=0,this.remainingSeconds=0,this.isRunning=false,this.totalPointsEarned=0});
  bool get isComplete=>phase==ChainPhase.complete;
  bool get isFocusing=>phase==ChainPhase.focusing;
  bool get isOnBreak=>phase==ChainPhase.shortBreak||phase==ChainPhase.longBreak;
  double get overallProgress=>(completedPomodoros/totalPomodoros).clamp(0.0,1.0);
  double get phaseProgress{
    final total=_phaseSecs; if(total==0)return 0;
    return((total-remainingSeconds)/total).clamp(0.0,1.0);
  }
  int get _phaseSecs{
    switch(phase){
      case ChainPhase.focusing:return pomodoroMinutes*60;
      case ChainPhase.shortBreak:return shortBreakMinutes*60;
      case ChainPhase.longBreak:return longBreakMinutes*60;
      default:return 0;
    }
  }
  String get remainingLabel{final m=remainingSeconds~/60,s=remainingSeconds%60;
    return '${m.toString().padLeft(2,'0')}:${s.toString().padLeft(2,'0')}';}
  String get phaseLabel{
    switch(phase){
      case ChainPhase.focusing:return 'Focus #${completedPomodoros+1} of $totalPomodoros';
      case ChainPhase.shortBreak:return 'Short Break ☕';
      case ChainPhase.longBreak:return 'Long Break 🧘';
      case ChainPhase.complete:return 'Chain Complete! 🎉';
      case ChainPhase.idle:return 'Ready';
    }
  }
  ChainModeState copyWith({ChainPhase? phase,int? totalPomodoros,int? completedPomodoros,
    int? remainingSeconds,bool? isRunning,int? totalPointsEarned})=>ChainModeState(
    phase:phase??this.phase,totalPomodoros:totalPomodoros??this.totalPomodoros,
    completedPomodoros:completedPomodoros??this.completedPomodoros,
    remainingSeconds:remainingSeconds??this.remainingSeconds,
    isRunning:isRunning??this.isRunning,totalPointsEarned:totalPointsEarned??this.totalPointsEarned);
}

class ChainModeNotifier extends StateNotifier<ChainModeState> {
  final UserNotifier _userNotifier; final NotificationService _notifs;
  Timer? _timer;
  ChainModeNotifier(this._userNotifier,this._notifs):super(const ChainModeState());

  void startChain({int pomodoros=4}){
    _timer?.cancel();
    state=ChainModeState(phase:ChainPhase.focusing,totalPomodoros:pomodoros,
        remainingSeconds:ChainModeState.pomodoroMinutes*60,isRunning:true);
    _timer=Timer.periodic(const Duration(seconds:1),(_)=>_tick());
  }

  void _tick(){
    if(!state.isRunning)return;
    if(state.remainingSeconds<=1)_advancePhase();
    else state=state.copyWith(remainingSeconds:state.remainingSeconds-1);
  }

  Future<void> _advancePhase() async {
    switch(state.phase){
      case ChainPhase.focusing:
        final pts=AppPoints.forSession(ChainModeState.pomodoroMinutes);
        final completed=state.completedPomodoros+1;
        await _userNotifier.recordSessionCompleted(ChainModeState.pomodoroMinutes);
        await _userNotifier.awardPoints(pts);
        await _userNotifier.updateStreak();
        if(completed>=state.totalPomodoros){
          final bonus=pts*completed~/2;
          await _userNotifier.awardPoints(bonus);
          _timer?.cancel();
          state=state.copyWith(phase:ChainPhase.complete,completedPomodoros:completed,
              isRunning:false,totalPointsEarned:state.totalPointsEarned+pts+bonus);
          await _notifs.showSessionCompleteNotification(pointsEarned:state.totalPointsEarned);
        } else {
          final isLong=completed%ChainModeState.pomodorosBeforeLongBreak==0;
          state=state.copyWith(
              phase:isLong?ChainPhase.longBreak:ChainPhase.shortBreak,
              completedPomodoros:completed,
              remainingSeconds:isLong?ChainModeState.longBreakMinutes*60:ChainModeState.shortBreakMinutes*60,
              totalPointsEarned:state.totalPointsEarned+pts);
        }
      case ChainPhase.shortBreak:case ChainPhase.longBreak:
        state=state.copyWith(phase:ChainPhase.focusing,remainingSeconds:ChainModeState.pomodoroMinutes*60);
      default:break;
    }
  }

  void skipBreak(){if(!state.isOnBreak)return;
    state=state.copyWith(phase:ChainPhase.focusing,remainingSeconds:ChainModeState.pomodoroMinutes*60);}
  void pause(){_timer?.cancel();state=state.copyWith(isRunning:false);}
  void resume(){if(state.isRunning)return;state=state.copyWith(isRunning:true);
    _timer=Timer.periodic(const Duration(seconds:1),(_)=>_tick());}
  void abort(){_timer?.cancel();state=const ChainModeState();}
  void reset(){_timer?.cancel();state=const ChainModeState();}
  @override void dispose(){_timer?.cancel();super.dispose();}
}

final chainModeProvider=StateNotifierProvider<ChainModeNotifier,ChainModeState>((ref)=>
    ChainModeNotifier(ref.read(userProvider.notifier),ref.read(notificationServiceProvider)));
