
import 'package:flutter/material.dart';
class ProBadge extends StatelessWidget {
  final double size;
  const ProBadge({super.key,this.size=16});
  @override
  Widget build(BuildContext context)=>Container(
    padding:EdgeInsets.symmetric(horizontal:size*0.5,vertical:size*0.2),
    decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFFB300),Color(0xFFFF6F00)]),
      borderRadius:BorderRadius.circular(999)),
    child:Text('✨ PRO',style:TextStyle(fontSize:size*0.65,fontWeight:FontWeight.w800,color:Colors.white,letterSpacing:0.5)));
}
