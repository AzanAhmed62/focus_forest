
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../providers/user_provider.dart';

class BadgeUnlockListener extends ConsumerWidget {
  final Widget child;
  const BadgeUnlockListener({super.key,required this.child});
  @override
  Widget build(BuildContext context,WidgetRef ref){
    ref.listen<UserState>(userProvider,(prev,next){
      if(next.newlyUnlockedBadgeIds.isNotEmpty){
        for(final id in next.newlyUnlockedBadgeIds){
          final def=BadgeDefinitions.all.firstWhere((b)=>b['id']==id,orElse:()=>{});
          if(def.isNotEmpty&&context.mounted){
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              duration:const Duration(seconds:4),behavior:SnackBarBehavior.floating,
              backgroundColor:Color(def['color'] as int),
              shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(AppRadius.lg)),
              content:Row(children:[
                Text(def['icon'] as String,style:const TextStyle(fontSize:28)),
                const SizedBox(width:AppSpacing.md),
                Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
                  const Text('🏅 Badge Unlocked!',style:TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w500)),
                  Text(def['name'] as String,style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w700))]))
              ])));
          }
        }
        ref.read(userProvider.notifier).clearNewBadges();
      }
    });
    return child;
  }
}
