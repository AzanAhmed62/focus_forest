
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/models/focus_session_model.dart';
import '../../../shared/providers/focus_session_provider.dart';
import '../../../shared/providers/challenge_provider.dart';
import '../../../shared/providers/weekly_challenge_provider.dart';
import '../../../shared/providers/user_provider.dart';
import '../../../shared/providers/social_room_provider.dart';
import '../../../shared/widgets/share_session_card.dart';
import '../../../features/ambient_sound/widgets/ambient_player_bar.dart';
import '../widgets/circular_timer.dart';

class FocusSessionScreen extends ConsumerStatefulWidget {
  final int initialMinutes; final String initialType;
  const FocusSessionScreen({super.key,this.initialMinutes=25,this.initialType='pomodoro'});
  @override ConsumerState<FocusSessionScreen> createState()=>_FocusSessionScreenState();
}

class _FocusSessionScreenState extends ConsumerState<FocusSessionScreen> with TickerProviderStateMixin {
  late int _selectedMinutes; late SessionType _selectedType;
  late AnimationController _celebCtrl;
  bool _started=false;

  @override void initState(){
    super.initState();
    _selectedMinutes=widget.initialMinutes;
    _selectedType=SessionType.values.firstWhere((t)=>t.name==widget.initialType,orElse:()=>SessionType.pomodoro);
    _celebCtrl=AnimationController(vsync:this,duration:const Duration(milliseconds:600));
  }
  @override void dispose(){_celebCtrl.dispose();super.dispose();}

  void _start(){
    HapticFeedback.mediumImpact();
    ref.read(focusSessionProvider.notifier).startSession(durationMinutes:_selectedMinutes,type:_selectedType);
    setState(()=>_started=true);
  }
  void _pauseResume(){
    HapticFeedback.lightImpact();
    final s=ref.read(focusSessionProvider);
    if(s.isActive)ref.read(focusSessionProvider.notifier).pauseSession();
    else if(s.isPaused)ref.read(focusSessionProvider.notifier).resumeSession();
  }
  Future<void> _abort() async {
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('End Session?'),
      content:const Text("Your progress won't be saved. Are you sure?"),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Keep Going')),
        TextButton(onPressed:()=>Navigator.pop(ctx,true),style:TextButton.styleFrom(foregroundColor:AppColors.error),child:const Text('End Session')),
      ]));
    if(ok==true&&mounted){
      await ref.read(focusSessionProvider.notifier).abortSession();
      setState(()=>_started=false);
    }
  }
  void _onComplete(){
    HapticFeedback.heavyImpact();
    _celebCtrl.forward(from:0);
    final s=ref.read(focusSessionProvider);
    final mins=s.durationMinutes;
    ref.read(challengeProvider.notifier).recordFocusSessionCompleted(mins);
    ref.read(weeklyChallengeProvider.notifier).recordProgress(minutes:mins,sessions:1,
      streakDays:ref.read(userProvider).user?.currentStreak??0);
    final streak=ref.read(userProvider).user?.currentStreak??0;
    ref.read(socialRoomProvider.notifier).recordSessionProgress(minutes:mins,currentStreak:streak);
  }
  void _reset(){ref.read(focusSessionProvider.notifier).reset();context.go('/home');}

  @override
  Widget build(BuildContext context){
    final session=ref.watch(focusSessionProvider);
    if(session.isCompleted&&_started){
      WidgetsBinding.instance.addPostFrameCallback((_){_onComplete();setState(()=>_started=false);});
    }
    return PopScope(canPop:!session.isRunning,
      onPopInvokedWithResult:(didPop,_){if(!didPop)_abort();},
      child:Scaffold(
        appBar:AppBar(
          title:Text(session.isRunning?session.type.label:'Focus Session'),
          leading:IconButton(icon:const Icon(Icons.close),
            onPressed:session.isRunning?_abort:()=>context.go('/home'))),
        body:session.isCompleted
          ?_CompletionView(session:session,onDone:_reset,anim:_celebCtrl)
          :_SessionView(session:session,selMins:_selectedMinutes,selType:_selectedType,
            onTypeSelect:(t)=>setState((){_selectedType=t;_selectedMinutes=t.defaultMinutes;}),
            onMinsChange:(m)=>setState(()=>_selectedMinutes=m),
            onStart:_start,onPauseResume:_pauseResume,onAbort:_abort)));
  }
}

class _SessionView extends StatelessWidget {
  final FocusSessionState session; final int selMins; final SessionType selType;
  final ValueChanged<SessionType> onTypeSelect; final ValueChanged<int> onMinsChange;
  final VoidCallback onStart,onPauseResume,onAbort;
  const _SessionView({required this.session,required this.selMins,required this.selType,
    required this.onTypeSelect,required this.onMinsChange,required this.onStart,
    required this.onPauseResume,required this.onAbort});
  @override
  Widget build(BuildContext context){
    final theme=Theme.of(context); final isRunning=session.isRunning;
    return SingleChildScrollView(padding:const EdgeInsets.symmetric(horizontal:AppSpacing.lg,vertical:AppSpacing.xl),
      child:Column(children:[
        if(!isRunning)...[
          SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(
            children:SessionType.values.map((t){
              final sel=t==selType;
              return Padding(padding:const EdgeInsets.only(right:AppSpacing.sm),
                child:GestureDetector(onTap:()=>onTypeSelect(t),child:AnimatedContainer(
                  duration:const Duration(milliseconds:200),
                  padding:const EdgeInsets.symmetric(horizontal:14,vertical:8),
                  decoration:BoxDecoration(
                    color:sel?AppColors.primary:AppColors.primary.withOpacity(0.08),
                    borderRadius:BorderRadius.circular(AppRadius.full)),
                  child:Row(children:[Text(t.emoji,style:const TextStyle(fontSize:14)),const SizedBox(width:6),
                    Text(t.label,style:TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:sel?Colors.white:AppColors.primary))]))));
            }).toList())),
          const SizedBox(height:AppSpacing.xl),
        ],
        CircularTimer(
          progress:isRunning?session.progressFraction:0.0,
          timeLabel:isRunning?session.remainingLabel:'${selMins.toString().padLeft(2,'0')}:00',
          statusLabel:isRunning?(session.isPaused?'Paused':'Focusing...'):'Ready to focus'),
        const SizedBox(height:AppSpacing.md),
        const AmbientPlayerBar(),
        const SizedBox(height:AppSpacing.lg),
        if(!isRunning)...[
          Wrap(spacing:AppSpacing.sm,runSpacing:AppSpacing.sm,alignment:WrapAlignment.center,
            children:SessionDurations.quickPick.map((m){
              final sel=m==selMins;
              return GestureDetector(onTap:()=>onMinsChange(m),child:AnimatedContainer(
                duration:const Duration(milliseconds:150),width:64,
                padding:const EdgeInsets.symmetric(vertical:8),
                decoration:BoxDecoration(
                  color:sel?AppColors.primary:theme.colorScheme.surface,
                  border:Border.all(color:sel?AppColors.primary:theme.colorScheme.outlineVariant),
                  borderRadius:BorderRadius.circular(AppRadius.md)),
                child:Text('$m min',textAlign:TextAlign.center,style:TextStyle(fontSize:13,
                  fontWeight:FontWeight.w600,color:sel?Colors.white:theme.colorScheme.onSurface))));
            }).toList()),
          const SizedBox(height:AppSpacing.lg),
          Container(padding:const EdgeInsets.symmetric(horizontal:AppSpacing.lg,vertical:AppSpacing.sm),
            decoration:BoxDecoration(color:AppColors.gold.withOpacity(0.1),borderRadius:BorderRadius.circular(AppRadius.full)),
            child:Text('⭐ Complete to earn ${AppPoints.forSession(selMins)} pts',
              style:const TextStyle(color:AppColors.gold,fontWeight:FontWeight.w600,fontSize:14))),
          const SizedBox(height:AppSpacing.xl),
          SizedBox(width:double.infinity,child:ElevatedButton(onPressed:onStart,
            style:ElevatedButton.styleFrom(padding:const EdgeInsets.symmetric(vertical:18),
              shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(AppRadius.lg))),
            child:const Text('🍅  Start Focus',style:TextStyle(fontSize:17,fontWeight:FontWeight.w700)))),
        ] else Row(mainAxisAlignment:MainAxisAlignment.center,children:[
          _Btn(icon:session.isActive?Icons.pause_rounded:Icons.play_arrow_rounded,
            label:session.isActive?'Pause':'Resume',onTap:onPauseResume,large:true),
          const SizedBox(width:AppSpacing.lg),
          _Btn(icon:Icons.stop_rounded,label:'Stop',onTap:onAbort,color:AppColors.error),
        ]),
      ]));
  }
}

class _Btn extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap; final Color? color; final bool large;
  const _Btn({required this.icon,required this.label,required this.onTap,this.color,this.large=false});
  @override
  Widget build(BuildContext context){
    final c=color??AppColors.primary; final sz=large?68.0:54.0;
    return GestureDetector(onTap:onTap,child:Column(children:[
      Container(width:sz,height:sz,decoration:BoxDecoration(color:c.withOpacity(0.1),shape:BoxShape.circle,
        border:Border.all(color:c.withOpacity(0.3),width:2)),
        child:Icon(icon,color:c,size:large?32:26)),
      const SizedBox(height:6),
      Text(label,style:TextStyle(fontSize:12,color:c,fontWeight:FontWeight.w500))]));
  }
}

class _CompletionView extends StatelessWidget {
  final FocusSessionState session; final VoidCallback onDone; final AnimationController anim;
  const _CompletionView({required this.session,required this.onDone,required this.anim});
  @override
  Widget build(BuildContext context){
    final theme=Theme.of(context);
    return Center(child:Padding(padding:const EdgeInsets.all(AppSpacing.xl),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
      ScaleTransition(scale:Tween(begin:0.5,end:1.0).animate(CurvedAnimation(parent:anim,curve:Curves.elasticOut)),
        child:const Text('🎉',style:TextStyle(fontSize:96))),
      const SizedBox(height:AppSpacing.lg),
      Text('Session Complete!',style:theme.textTheme.headlineMedium?.copyWith(color:AppColors.primary)),
      const SizedBox(height:AppSpacing.md),
      Text('You stayed focused for ${session.durationMinutes} minutes. Amazing work!',
        textAlign:TextAlign.center,style:theme.textTheme.bodyLarge?.copyWith(color:theme.colorScheme.onSurface.withOpacity(0.65))),
      const SizedBox(height:AppSpacing.xl),
      Container(padding:const EdgeInsets.all(AppSpacing.lg),
        decoration:BoxDecoration(color:AppColors.gold.withOpacity(0.1),borderRadius:BorderRadius.circular(AppRadius.xl),
          border:Border.all(color:AppColors.gold.withOpacity(0.3))),
        child:Row(mainAxisSize:MainAxisSize.min,children:[
          const Text('⭐',style:TextStyle(fontSize:36)),
          const SizedBox(width:AppSpacing.md),
          Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('+${session.pointsEarned} Points Earned!',style:const TextStyle(fontSize:20,fontWeight:FontWeight.w800,color:AppColors.gold)),
            const Text('Keep it up to level up faster!',style:TextStyle(fontSize:13,color:AppColors.gold))])])),
      const SizedBox(height:AppSpacing.xl),
      Row(children:[
        Expanded(child:ElevatedButton(onPressed:onDone,
          style:ElevatedButton.styleFrom(padding:const EdgeInsets.symmetric(vertical:16),
            shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(AppRadius.lg))),
          child:const Text('Back to Home',style:TextStyle(fontSize:16,fontWeight:FontWeight.w700)))),
        const SizedBox(width:AppSpacing.sm),
        ShareSessionButton(durationMinutes:session.durationMinutes,pointsEarned:session.pointsEarned),
      ]),
    ])));
  }
}
