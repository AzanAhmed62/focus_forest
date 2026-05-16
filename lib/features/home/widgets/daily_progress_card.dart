
import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/models/daily_stats_model.dart';

class DailyProgressCard extends StatelessWidget {
  final UserModel user; final DailyStatsModel todayStats;
  const DailyProgressCard({super.key,required this.user,required this.todayStats});
  @override
  Widget build(BuildContext context){
    final theme=Theme.of(context);
    final progress=(todayStats.focusMinutes/user.dailyGoalMinutes).clamp(0.0,1.0);
    return Card(child:Padding(padding:const EdgeInsets.all(AppSpacing.lg),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        Text("Today's Progress",style:theme.textTheme.titleSmall),
        const Spacer(),
        Text('${(progress*100).round()}%',style:theme.textTheme.titleSmall?.copyWith(color:theme.colorScheme.primary)),
      ]),
      const SizedBox(height:AppSpacing.md),
      LinearPercentIndicator(percent:progress,lineHeight:12,padding:EdgeInsets.zero,
        backgroundColor:theme.colorScheme.primary.withOpacity(0.1),progressColor:theme.colorScheme.primary,
        barRadius:const Radius.circular(AppRadius.full),animation:true,animationDuration:800),
      const SizedBox(height:AppSpacing.sm),
      Text('${todayStats.focusMinutes} / ${user.dailyGoalMinutes} min focused today',
        style:theme.textTheme.bodySmall?.copyWith(color:theme.colorScheme.onSurface.withOpacity(0.6))),
      const SizedBox(height:AppSpacing.md),
      Row(children:[
        _Chip('🍅','${todayStats.sessionsCompleted}','Sessions'),
        const SizedBox(width:AppSpacing.sm),
        _Chip('⭐','${todayStats.pointsEarned}','Points'),
        const SizedBox(width:AppSpacing.sm),
        _Chip('🎯','${todayStats.challengesCompleted}','Challenges'),
      ]),
    ])));
  }
}

class _Chip extends StatelessWidget {
  final String icon,label,sublabel;
  const _Chip(this.icon,this.label,this.sublabel);
  @override
  Widget build(BuildContext context){
    final theme=Theme.of(context);
    return Expanded(child:Container(
      padding:const EdgeInsets.symmetric(vertical:AppSpacing.sm),
      decoration:BoxDecoration(color:theme.colorScheme.primary.withOpacity(0.05),borderRadius:BorderRadius.circular(AppRadius.md)),
      child:Column(children:[
        Text(icon,style:const TextStyle(fontSize:18)),
        const SizedBox(height:2),
        Text(label,style:theme.textTheme.titleSmall?.copyWith(color:theme.colorScheme.primary)),
        Text(sublabel,style:theme.textTheme.bodySmall?.copyWith(fontSize:10,color:theme.colorScheme.onSurface.withOpacity(0.5))),
      ])));
  }
}
