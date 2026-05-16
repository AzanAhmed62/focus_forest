
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ScaffoldWithNav extends StatelessWidget {
  final Widget child; final String location;
  const ScaffoldWithNav({super.key,required this.child,required this.location});
  int _idx(String loc){
    if(loc.startsWith('/stats'))       return 1;
    if(loc.startsWith('/leaderboard')) return 2;
    if(loc.startsWith('/rewards'))     return 3;
    if(loc.startsWith('/shop'))        return 4;
    return 0;
  }
  @override
  Widget build(BuildContext context){
    final idx=_idx(location); final theme=Theme.of(context);
    return Scaffold(
      body:child,
      bottomNavigationBar:Container(
        decoration:BoxDecoration(
          color:theme.colorScheme.surface,
          border:Border(top:BorderSide(color:theme.colorScheme.outlineVariant.withOpacity(0.25))),
          boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.04),blurRadius:20,offset:const Offset(0,-4))]),
        child:SafeArea(top:false,child:Padding(
          padding:const EdgeInsets.symmetric(vertical:4),
          child:Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[
            _NavItem(icon:Icons.home_outlined,activeIcon:Icons.home_rounded,label:'Home',isSelected:idx==0,onTap:()=>context.go('/home')),
            _NavItem(icon:Icons.bar_chart_outlined,activeIcon:Icons.bar_chart_rounded,label:'Stats',isSelected:idx==1,onTap:()=>context.go('/stats')),
            _NavItem(icon:Icons.leaderboard_outlined,activeIcon:Icons.leaderboard_rounded,label:'Ranks',isSelected:idx==2,onTap:()=>context.go('/leaderboard')),
            _NavItem(icon:Icons.emoji_events_outlined,activeIcon:Icons.emoji_events_rounded,label:'Rewards',isSelected:idx==3,onTap:()=>context.go('/rewards')),
            _NavItem(icon:Icons.storefront_outlined,activeIcon:Icons.storefront_rounded,label:'Shop',isSelected:idx==4,onTap:()=>context.go('/shop')),
          ])))));
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon,activeIcon; final String label; final bool isSelected; final VoidCallback onTap;
  const _NavItem({required this.icon,required this.activeIcon,required this.label,required this.isSelected,required this.onTap});
  @override
  Widget build(BuildContext context){
    final color=isSelected?Theme.of(context).colorScheme.primary:Theme.of(context).colorScheme.onSurface.withOpacity(0.42);
    return InkWell(onTap:onTap,borderRadius:BorderRadius.circular(12),
      child:AnimatedContainer(duration:const Duration(milliseconds:200),
        padding:const EdgeInsets.symmetric(horizontal:12,vertical:7),
        decoration:BoxDecoration(
          color:isSelected?Theme.of(context).colorScheme.primary.withOpacity(0.08):Colors.transparent,
          borderRadius:BorderRadius.circular(12)),
        child:Column(mainAxisSize:MainAxisSize.min,children:[
          Icon(isSelected?activeIcon:icon,color:color,size:22),
          const SizedBox(height:2),
          Text(label,style:TextStyle(fontSize:10,fontWeight:isSelected?FontWeight.w700:FontWeight.w400,color:color))])));
  }
}
