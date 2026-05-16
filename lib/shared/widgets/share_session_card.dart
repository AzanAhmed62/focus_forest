
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_constants.dart';

class ShareSessionButton extends StatelessWidget {
  final int durationMinutes; final int pointsEarned; final int streak; final int level; final String userName;
  const ShareSessionButton({super.key,this.durationMinutes=25,this.pointsEarned=0,this.streak=0,this.level=1,this.userName='Focuser'});
  @override
  Widget build(BuildContext context){
    return OutlinedButton.icon(
      onPressed:(){
        final text='🌿 Focus Forest: I just focused for $durationMinutes min!\n'
            '⭐ +$pointsEarned pts  🔥 $streak-day streak  🏆 Level $level\n'
            'Join me on Focus Forest!';
        Share.share(text,subject:'I just completed a focus session!');
      },
      icon:const Icon(Icons.share_rounded,size:18),
      label:const Text('Share'),
      style:OutlinedButton.styleFrom(padding:const EdgeInsets.symmetric(horizontal:AppSpacing.lg,vertical:AppSpacing.sm)));
  }
}
