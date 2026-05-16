
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../core/constants/app_constants.dart';

class CircularTimer extends StatelessWidget {
  final double progress;
  final String timeLabel, statusLabel;
  final Color color;
  const CircularTimer({super.key,required this.progress,required this.timeLabel,
    required this.statusLabel,this.color=AppColors.primary});
  @override
  Widget build(BuildContext context){
    final theme=Theme.of(context);
    return SizedBox(width:260,height:260,child:Stack(alignment:Alignment.center,children:[
      CustomPaint(size:const Size(260,260),painter:_ArcPainter(progress:1.0,color:color.withOpacity(0.1),strokeWidth:16)),
      CustomPaint(size:const Size(260,260),painter:_ArcPainter(progress:progress,color:color,strokeWidth:16)),
      Column(mainAxisSize:MainAxisSize.min,children:[
        Text(timeLabel,style:TextStyle(fontSize:54,fontWeight:FontWeight.w800,
          color:theme.colorScheme.onSurface,letterSpacing:-2)),
        const SizedBox(height:4),
        Text(statusLabel,style:TextStyle(fontSize:14,fontWeight:FontWeight.w500,
          color:theme.colorScheme.onSurface.withOpacity(0.5))),
      ]),
    ]));
  }
}

class _ArcPainter extends CustomPainter {
  final double progress,strokeWidth; final Color color;
  const _ArcPainter({required this.progress,required this.color,required this.strokeWidth});
  @override
  void paint(Canvas canvas,Size size){
    final center=Offset(size.width/2,size.height/2);
    final radius=(size.width/2)-strokeWidth/2;
    final paint=Paint()..color=color..style=PaintingStyle.stroke
      ..strokeWidth=strokeWidth..strokeCap=StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center:center,radius:radius),
      -math.pi/2,2*math.pi*progress,false,paint);
  }
  @override bool shouldRepaint(_ArcPainter o)=>o.progress!=progress||o.color!=color;
}
