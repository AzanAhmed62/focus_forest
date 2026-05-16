
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/avatar_constants.dart';
import '../../../shared/providers/user_provider.dart';
import '../../../shared/providers/challenge_provider.dart';
import '../../../shared/providers/stats_provider.dart';
import '../../../shared/providers/shop_provider.dart';
import '../../../shared/providers/weekly_challenge_provider.dart';
import '../../../shared/providers/subscription_provider.dart';
import '../../../shared/models/weekly_challenge_model.dart';
import '../../../shared/widgets/motivational_quote.dart';
import '../widgets/streak_card.dart';
import '../widgets/challenge_card.dart';
import '../widgets/daily_progress_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context,WidgetRef ref){
    final user=ref.watch(userProvider).user;
    final challenges=ref.watch(challengeProvider);
    final stats=ref.watch(statsProvider);
    final shop=ref.watch(shopProvider);
    final wc=ref.watch(weeklyChallengeProvider);
    final isPro=ref.watch(subscriptionProvider).isPro;
    if(user==null)return const SizedBox.shrink();
    final h=DateTime.now().hour;
    final greeting=h<12?'Good morning':h<17?'Good afternoon':'Good evening';
    final avatarEmoji=AvatarDefinitions.byId(shop.activeAvatarId)['emoji'] as String;
    return Scaffold(body:CustomScrollView(slivers:[
      SliverAppBar(floating:true,snap:true,titleSpacing:AppSpacing.md,
        title:Row(children:[
          GestureDetector(onTap:()=>context.go('/shop'),child:Container(width:40,height:40,
            decoration:BoxDecoration(color:Theme.of(context).colorScheme.primary.withOpacity(0.1),shape:BoxShape.circle),
            child:Center(child:Text(avatarEmoji,style:const TextStyle(fontSize:20))))),
          const SizedBox(width:AppSpacing.sm),
          Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('$greeting, ${user.name}! 👋',style:Theme.of(context).textTheme.titleMedium),
            Text('Level ${user.level} · ${user.totalPoints} pts',
              style:Theme.of(context).textTheme.bodySmall?.copyWith(color:Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
          ]),
        ]),
        actions:[
          Stack(alignment:Alignment.center,children:[
            SizedBox(width:40,height:40,child:CircularProgressIndicator(
              value:user.levelProgress,strokeWidth:3,
              backgroundColor:Theme.of(context).colorScheme.primary.withOpacity(0.15),
              valueColor:AlwaysStoppedAnimation(Theme.of(context).colorScheme.primary))),
            Text('${user.level}',style:TextStyle(fontSize:13,fontWeight:FontWeight.w800,color:Theme.of(context).colorScheme.primary)),
          ]),
          if(isPro)const Padding(padding:EdgeInsets.only(right:2),child:Text('✨',style:TextStyle(fontSize:14))),
          IconButton(icon:const Icon(Icons.settings_outlined),onPressed:()=>context.go('/settings')),
        ]),
      SliverPadding(padding:const EdgeInsets.fromLTRB(AppSpacing.md,AppSpacing.sm,AppSpacing.md,AppSpacing.xl),
        sliver:SliverList(delegate:SliverChildListDelegate([
          StreakCard(user:user),
          const SizedBox(height:AppSpacing.md),
          if(!stats.isLoading)DailyProgressCard(user:user,todayStats:stats.today),
          if(!stats.isLoading)const SizedBox(height:AppSpacing.md),
          if(wc!=null)_WeeklyChallengeCard(challenge:wc),
          if(wc!=null)const SizedBox(height:AppSpacing.md),
          Row(children:[
            Expanded(flex:3,child:GestureDetector(onTap:()=>context.push('/focus',extra:{'minutes':25,'type':'pomodoro'}),
              child:Container(padding:const EdgeInsets.all(AppSpacing.md),
                decoration:BoxDecoration(color:AppColors.primaryDark,borderRadius:BorderRadius.circular(AppRadius.xl),
                  boxShadow:[BoxShadow(color:AppColors.primaryDark.withOpacity(0.22),blurRadius:14,offset:const Offset(0,5))]),
                child:Row(children:[
                  const Text('🍅',style:TextStyle(fontSize:36)),
                  const SizedBox(width:AppSpacing.sm),
                  Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                    const Text('Focus Session',style:TextStyle(color:Colors.white,fontSize:15,fontWeight:FontWeight.w700)),
                    Text('25 min · 150 pts',style:TextStyle(color:Colors.white.withOpacity(0.65),fontSize:12)),
                  ])),
                  Icon(Icons.play_arrow_rounded,color:Colors.white.withOpacity(0.8),size:26),
                ])))),
            const SizedBox(width:AppSpacing.sm),
            Expanded(flex:2,child:GestureDetector(onTap:()=>context.push('/chain'),
              child:Container(padding:const EdgeInsets.all(AppSpacing.md),
                decoration:BoxDecoration(color:AppColors.accent,borderRadius:BorderRadius.circular(AppRadius.xl),
                  boxShadow:[BoxShadow(color:AppColors.accent.withOpacity(0.22),blurRadius:14,offset:const Offset(0,5))]),
                child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  const Text('🔗',style:TextStyle(fontSize:28)),
                  const SizedBox(height:4),
                  const Text('Chain Mode',style:TextStyle(color:Colors.white,fontSize:13,fontWeight:FontWeight.w700)),
                  Text('4× Pomodoro',style:TextStyle(color:Colors.white.withOpacity(0.7),fontSize:11)),
                ])))),
          ]),
          const SizedBox(height:AppSpacing.md),
          Row(children:[
            GestureDetector(onTap:()=>context.push('/social'),child:Container(
              padding:const EdgeInsets.symmetric(horizontal:AppSpacing.md,vertical:AppSpacing.sm),
              decoration:BoxDecoration(color:Theme.of(context).colorScheme.primary.withOpacity(0.07),borderRadius:BorderRadius.circular(AppRadius.lg),
                border:Border.all(color:Theme.of(context).colorScheme.primary.withOpacity(0.2))),
              child:Row(children:[const Text('👥',style:TextStyle(fontSize:16)),const SizedBox(width:6),
                Text('Social Rooms',style:TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:Theme.of(context).colorScheme.primary))]))),
            const SizedBox(width:AppSpacing.sm),
            GestureDetector(onTap:()=>context.push('/sounds'),child:Container(
              padding:const EdgeInsets.symmetric(horizontal:AppSpacing.md,vertical:AppSpacing.sm),
              decoration:BoxDecoration(color:AppColors.accent.withOpacity(0.07),borderRadius:BorderRadius.circular(AppRadius.lg),
                border:Border.all(color:AppColors.accent.withOpacity(0.2))),
              child:Row(children:[const Text('🎧',style:TextStyle(fontSize:16)),const SizedBox(width:6),
                Text('Sounds',style:TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:AppColors.accent))]))),
            const SizedBox(width:AppSpacing.sm),
            GestureDetector(onTap:()=>context.push('/analytics'),child:Container(
              padding:const EdgeInsets.symmetric(horizontal:AppSpacing.md,vertical:AppSpacing.sm),
              decoration:BoxDecoration(color:AppColors.gold.withOpacity(0.07),borderRadius:BorderRadius.circular(AppRadius.lg),
                border:Border.all(color:AppColors.gold.withOpacity(0.2))),
              child:Row(children:[const Text('📊',style:TextStyle(fontSize:16)),const SizedBox(width:6),
                Text('Analytics',style:TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:AppColors.gold))]))),
          ]),
          const SizedBox(height:AppSpacing.lg),
          Row(children:[
            Text("Today's Challenges",style:Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            if(challenges.completedCount>0)Text('${challenges.completedCount}/${challenges.todaysChallenges.length} done',
              style:Theme.of(context).textTheme.bodySmall?.copyWith(color:AppColors.success,fontWeight:FontWeight.w600)),
          ]),
          const SizedBox(height:AppSpacing.sm),
          if(challenges.isLoading)const Center(child:Padding(padding:EdgeInsets.all(AppSpacing.lg),child:CircularProgressIndicator()))
          else...challenges.todaysChallenges.map((c)=>Padding(padding:const EdgeInsets.only(bottom:AppSpacing.sm),child:ChallengeCard(challenge:c))),
          const SizedBox(height:AppSpacing.lg),
          const MotivationalQuoteWidget(),
          const SizedBox(height:AppSpacing.xl),
        ]))),
    ]));
  }
}

class _WeeklyChallengeCard extends StatelessWidget {
  final WeeklyChallengeModel challenge;
  const _WeeklyChallengeCard({required this.challenge});
  @override
  Widget build(BuildContext context){
    final theme=Theme.of(context);
    final daysLeft=challenge.weekEndDate.difference(DateTime.now()).inDays;
    final done=challenge.isCompleted;
    return Card(child:Padding(padding:const EdgeInsets.all(AppSpacing.md),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:3),
          decoration:BoxDecoration(color:AppColors.gold.withOpacity(0.12),borderRadius:BorderRadius.circular(AppRadius.full)),
          child:const Text('📅  WEEKLY CHALLENGE',style:TextStyle(fontSize:10,fontWeight:FontWeight.w700,color:AppColors.gold,letterSpacing:0.8))),
        const Spacer(),
        if(!done)Text('$daysLeft days left',style:theme.textTheme.bodySmall?.copyWith(
          color:daysLeft<=2?AppColors.warning:theme.colorScheme.onSurface.withOpacity(0.45),fontWeight:FontWeight.w500))
        else const Text('Completed ✓',style:TextStyle(color:AppColors.success,fontSize:12,fontWeight:FontWeight.w700)),
      ]),
      const SizedBox(height:AppSpacing.sm),
      Row(children:[
        Text(challenge.icon,style:const TextStyle(fontSize:28)),
        const SizedBox(width:AppSpacing.sm),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(challenge.title,style:theme.textTheme.titleSmall),
          Text(challenge.description,style:theme.textTheme.bodySmall?.copyWith(color:theme.colorScheme.onSurface.withOpacity(0.55)),maxLines:2,overflow:TextOverflow.ellipsis),
        ])),
        const SizedBox(width:AppSpacing.sm),
        Column(children:[Text('+${challenge.pointsReward}',style:const TextStyle(color:AppColors.gold,fontSize:15,fontWeight:FontWeight.w800)),
          const Text('pts',style:TextStyle(color:AppColors.gold,fontSize:10))]),
      ]),
      const SizedBox(height:AppSpacing.sm),
      LinearPercentIndicator(percent:challenge.progress,lineHeight:8,padding:EdgeInsets.zero,
        backgroundColor:AppColors.gold.withOpacity(0.1),progressColor:done?AppColors.success:AppColors.gold,
        barRadius:const Radius.circular(AppRadius.full),
        trailing:Padding(padding:const EdgeInsets.only(left:8),
          child:Text(challenge.progressLabel,style:TextStyle(fontSize:11,color:theme.colorScheme.onSurface.withOpacity(0.5),fontWeight:FontWeight.w500)))),
    ])));
  }
}
