
import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/models/challenge_model.dart';

class ChallengeCard extends StatelessWidget {
  final ChallengeModel challenge; final VoidCallback? onStart;
  const ChallengeCard({super.key,required this.challenge,this.onStart});
  @override
  Widget build(BuildContext context){
    final theme=Theme.of(context);
    final done=challenge.isCompleted;
    final color=done?AppColors.success:theme.colorScheme.primary;
    return Card(child:Padding(padding:const EdgeInsets.all(AppSpacing.md),child:Row(children:[
      Container(width:52,height:52,decoration:BoxDecoration(color:color.withOpacity(0.1),borderRadius:BorderRadius.circular(AppRadius.md)),
        child:Center(child:Text(challenge.icon,style:const TextStyle(fontSize:26)))),
      const SizedBox(width:AppSpacing.md),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[
          Expanded(child:Text(challenge.title,style:theme.textTheme.titleSmall?.copyWith(
            decoration:done?TextDecoration.lineThrough:null,
            color:done?theme.colorScheme.onSurface.withOpacity(0.5):null))),
          if(done)Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:3),
            decoration:BoxDecoration(color:AppColors.success.withOpacity(0.1),borderRadius:BorderRadius.circular(AppRadius.full)),
            child:const Text('Done ✓',style:TextStyle(color:AppColors.success,fontSize:11,fontWeight:FontWeight.w600))),
        ]),
        const SizedBox(height:4),
        Text(challenge.description,style:theme.textTheme.bodySmall?.copyWith(color:theme.colorScheme.onSurface.withOpacity(0.6)),maxLines:2,overflow:TextOverflow.ellipsis),
        const SizedBox(height:8),
        LinearPercentIndicator(percent:challenge.progress,lineHeight:6,padding:EdgeInsets.zero,
          backgroundColor:color.withOpacity(0.1),progressColor:color,barRadius:const Radius.circular(AppRadius.full),
          trailing:Padding(padding:const EdgeInsets.only(left:8),child:Text(challenge.progressLabel,
            style:TextStyle(fontSize:11,color:theme.colorScheme.onSurface.withOpacity(0.55),fontWeight:FontWeight.w500)))),
      ])),
      const SizedBox(width:AppSpacing.sm),
      Column(children:[
        Text('+${challenge.pointsReward}',style:const TextStyle(color:AppColors.gold,fontSize:14,fontWeight:FontWeight.w700)),
        const Text('pts',style:TextStyle(color:AppColors.gold,fontSize:10))]),
    ])));
  }
}
