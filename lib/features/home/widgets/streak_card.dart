
import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/models/user_model.dart';

class StreakCard extends StatelessWidget {
  final UserModel user;
  const StreakCard({super.key,required this.user});
  @override
  Widget build(BuildContext context)=>Container(
    padding:const EdgeInsets.all(AppSpacing.lg),
    decoration:BoxDecoration(
      gradient:const LinearGradient(colors:[Color(0xFF2E7D52),Color(0xFF00BFA5)],begin:Alignment.topLeft,end:Alignment.bottomRight),
      borderRadius:BorderRadius.circular(AppRadius.xl),
      boxShadow:[BoxShadow(color:AppColors.primary.withOpacity(0.3),blurRadius:20,offset:const Offset(0,8))]),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        Container(padding:const EdgeInsets.all(AppSpacing.sm),
          decoration:BoxDecoration(color:Colors.white.withOpacity(0.2),borderRadius:BorderRadius.circular(AppRadius.md)),
          child:const Text('🔥',style:TextStyle(fontSize:22))),
        const SizedBox(width:AppSpacing.md),
        const Text('Your Streak',style:TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w600)),
      ]),
      const SizedBox(height:AppSpacing.lg),
      Row(crossAxisAlignment:CrossAxisAlignment.end,children:[
        Text('${user.currentStreak}',style:const TextStyle(color:Colors.white,fontSize:64,fontWeight:FontWeight.w800,height:1)),
        const Padding(padding:EdgeInsets.only(bottom:10,left:4),child:Text('days',style:TextStyle(color:Colors.white70,fontSize:18,fontWeight:FontWeight.w500))),
        const Spacer(),
        Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:6),
          decoration:BoxDecoration(color:Colors.white.withOpacity(0.2),borderRadius:BorderRadius.circular(AppRadius.full)),
          child:Column(children:[
            Text('${user.longestStreak}',style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w700)),
            const Text('Best',style:TextStyle(color:Colors.white60,fontSize:11))])),
      ]),
      const SizedBox(height:AppSpacing.md),
      _WeekDots(currentStreak:user.currentStreak),
      const SizedBox(height:AppSpacing.sm),
      Text(user.currentStreak==0?'Complete a session today to start your streak!':
        user.currentStreak==1?'Great start! Keep going tomorrow.':
        "Amazing! Don't break the chain! 💪",
        style:const TextStyle(color:Colors.white70,fontSize:13)),
    ]));
}

class _WeekDots extends StatelessWidget {
  final int currentStreak;
  const _WeekDots({required this.currentStreak});
  @override
  Widget build(BuildContext context){
    const days=['M','T','W','T','F','S','S'];
    final todayWd=DateTime.now().weekday;
    return Row(children:List.generate(7,(i){
      final dayNum=i+1;
      final filled=dayNum<=todayWd&&currentStreak>=(todayWd-dayNum+1);
      return Expanded(child:Column(children:[
        Container(width:28,height:28,margin:const EdgeInsets.symmetric(horizontal:2),
          decoration:BoxDecoration(
            color:filled?Colors.white.withOpacity(0.9):Colors.white.withOpacity(0.2),
            shape:BoxShape.circle,
            border:dayNum==todayWd?Border.all(color:Colors.white,width:2):null),
          child:filled?Center(child:Text('✓',style:TextStyle(color:AppColors.primary,fontSize:12,fontWeight:FontWeight.w700))):null),
        const SizedBox(height:3),
        Text(days[i],style:TextStyle(color:Colors.white.withOpacity(0.6),fontSize:10))]));
    }));
  }
}
