
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/focus_session_model.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import 'user_provider.dart';
import 'ambient_sound_provider.dart';
import '../../core/constants/app_constants.dart';

class FocusSessionState {
  final SessionStatus status;
  final SessionType type;
  final int durationMinutes, remainingSeconds, pointsEarned;
  final DateTime? startedAt, endedAt;
  final String? sessionId;
  const FocusSessionState({this.status=SessionStatus.active,this.type=SessionType.pomodoro,
    this.durationMinutes=25,this.remainingSeconds=0,this.startedAt,this.endedAt,
    this.pointsEarned=0,this.sessionId});
  factory FocusSessionState.idle()=>const FocusSessionState(status:SessionStatus.aborted);
  bool get isActive=>status==SessionStatus.active;
  bool get isPaused=>status==SessionStatus.paused;
  bool get isRunning=>isActive||isPaused;
  bool get isCompleted=>status==SessionStatus.completed;
  double get progressFraction{
    final total=durationMinutes*60;
    if(total==0)return 0;
    return((total-remainingSeconds)/total).clamp(0.0,1.0);
  }
  String get remainingLabel{
    final m=remainingSeconds~/60, s=remainingSeconds%60;
    return '${m.toString().padLeft(2,'0')}:${s.toString().padLeft(2,'0')}';
  }
  FocusSessionState copyWith({SessionStatus? status,SessionType? type,int? durationMinutes,
    int? remainingSeconds,DateTime? startedAt,DateTime? endedAt,int? pointsEarned,String? sessionId})=>
    FocusSessionState(status:status??this.status,type:type??this.type,
      durationMinutes:durationMinutes??this.durationMinutes,
      remainingSeconds:remainingSeconds??this.remainingSeconds,
      startedAt:startedAt??this.startedAt,endedAt:endedAt??this.endedAt,
      pointsEarned:pointsEarned??this.pointsEarned,sessionId:sessionId??this.sessionId);
}

class FocusSessionNotifier extends StateNotifier<FocusSessionState> {
  final StorageService _storage;
  final UserNotifier _userNotifier;
  final NotificationService _notifs;
  final AmbientSoundNotifier _ambientNotifier;
  Timer? _timer;

  FocusSessionNotifier(this._storage,this._userNotifier,this._notifs,this._ambientNotifier)
      : super(FocusSessionState.idle());

  void startSession({required int durationMinutes, required SessionType type}) {
    _timer?.cancel();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    state = FocusSessionState(status:SessionStatus.active,type:type,
        durationMinutes:durationMinutes,remainingSeconds:durationMinutes*60,
        startedAt:DateTime.now(),sessionId:id);
    _timer = Timer.periodic(const Duration(seconds:1),(_)=>_tick());
    _ambientNotifier.startPlaying();
  }

  void _tick() {
    if(!state.isActive)return;
    if(state.remainingSeconds<=1) _completeSession();
    else state=state.copyWith(remainingSeconds:state.remainingSeconds-1);
  }

  void pauseSession() {
    if(!state.isActive)return;
    _timer?.cancel(); _ambientNotifier.stopPlaying();
    state=state.copyWith(status:SessionStatus.paused);
  }
  void resumeSession() {
    if(!state.isPaused)return;
    _timer=Timer.periodic(const Duration(seconds:1),(_)=>_tick());
    _ambientNotifier.startPlaying();
    state=state.copyWith(status:SessionStatus.active);
  }

  Future<void> abortSession() async {
    _timer?.cancel(); _ambientNotifier.stopPlaying();
    if(state.sessionId==null)return;
    await _storage.saveSession(FocusSessionModel(id:state.sessionId!,type:state.type,
        durationMinutes:state.durationMinutes,status:SessionStatus.aborted,
        startedAt:state.startedAt??DateTime.now(),endedAt:DateTime.now()));
    state=FocusSessionState.idle();
  }

  Future<void> _completeSession() async {
    _timer?.cancel(); _ambientNotifier.stopPlaying();
    final pts=AppPoints.forSession(state.durationMinutes);
    final end=DateTime.now();
    await _storage.saveSession(FocusSessionModel(id:state.sessionId??'${end.millisecondsSinceEpoch}',
        type:state.type,durationMinutes:state.durationMinutes,status:SessionStatus.completed,
        startedAt:state.startedAt??end,endedAt:end,pointsEarned:pts));
    await _userNotifier.recordSessionCompleted(state.durationMinutes);
    await _userNotifier.awardPoints(pts);
    await _userNotifier.updateStreak();
    await _notifs.showSessionCompleteNotification(pointsEarned:pts);
    state=state.copyWith(status:SessionStatus.completed,remainingSeconds:0,endedAt:end,pointsEarned:pts);
  }

  void reset() { _timer?.cancel(); state=FocusSessionState.idle(); }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }
}

final focusSessionProvider=StateNotifierProvider<FocusSessionNotifier,FocusSessionState>((ref)=>
    FocusSessionNotifier(ref.read(storageServiceProvider),ref.read(userProvider.notifier),
        ref.read(notificationServiceProvider),ref.read(ambientSoundProvider.notifier)));
