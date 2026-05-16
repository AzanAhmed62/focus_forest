
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/providers/user_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override ConsumerState<OnboardingScreen> createState()=>_OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pc=PageController(); final _nc=TextEditingController();
  int _page=0; int _goal=60; bool _saving=false;
  final _goals=[30,45,60,90,120];
  @override void dispose(){_pc.dispose();_nc.dispose();super.dispose();}
  void _next(){
    if(_page==0&&_nc.text.trim().isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Please enter your name.')));return;
    }
    if(_page<2)_pc.nextPage(duration:const Duration(milliseconds:400),curve:Curves.easeInOut);
    else _finish();
  }
  Future<void> _finish() async {
    if(_saving)return; setState(()=>_saving=true);
    await ref.read(userProvider.notifier).completeOnboarding(name:_nc.text.trim(),dailyGoalMinutes:_goal);
    if(mounted)context.go('/home');
  }
  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:AppColors.primary,
    body:SafeArea(child:Column(children:[
      Padding(padding:const EdgeInsets.all(AppSpacing.lg),
        child:Row(mainAxisAlignment:MainAxisAlignment.center,
          children:List.generate(3,(i)=>AnimatedContainer(duration:const Duration(milliseconds:300),
            margin:const EdgeInsets.symmetric(horizontal:4),width:_page==i?24:8,height:8,
            decoration:BoxDecoration(color:_page==i?Colors.white:Colors.white.withOpacity(0.4),
              borderRadius:BorderRadius.circular(AppRadius.full)))))),
      Expanded(child:PageView(controller:_pc,physics:const NeverScrollableScrollPhysics(),
        onPageChanged:(i)=>setState(()=>_page=i),
        children:[_Page1(nc:_nc),_Page2(selected:_goal,options:_goals,onSelect:(v)=>setState(()=>_goal=v)),const _Page3()])),
      Padding(padding:const EdgeInsets.all(AppSpacing.lg),
        child:SizedBox(width:double.infinity,child:ElevatedButton(
          style:ElevatedButton.styleFrom(backgroundColor:Colors.white,foregroundColor:AppColors.primary,
            padding:const EdgeInsets.symmetric(vertical:18),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(AppRadius.lg))),
          onPressed:_saving?null:_next,
          child:_saving?const SizedBox(height:20,width:20,child:CircularProgressIndicator(strokeWidth:2)):
            Text(_page==2?"Let's Go! 🌱":'Continue',style:const TextStyle(fontSize:17,fontWeight:FontWeight.w700))))),
    ])));
}

class _Page1 extends StatelessWidget {
  final TextEditingController nc;
  const _Page1({required this.nc});
  @override
  Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(horizontal:AppSpacing.xl),
    child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('🌿',style:TextStyle(fontSize:72)),
      const SizedBox(height:AppSpacing.lg),
      const Text('Welcome to\nFocus Forest',style:TextStyle(fontSize:36,fontWeight:FontWeight.w800,color:Colors.white,height:1.15)),
      const SizedBox(height:AppSpacing.md),
      Text('Turn your daily focus time into a game. Grow your streak, earn rewards, and reclaim your attention.',
        style:TextStyle(fontSize:16,color:Colors.white.withOpacity(0.85),height:1.6)),
      const SizedBox(height:AppSpacing.xl),
      Text('What should we call you?',style:TextStyle(fontSize:14,fontWeight:FontWeight.w600,color:Colors.white.withOpacity(0.9))),
      const SizedBox(height:AppSpacing.sm),
      TextField(controller:nc,style:const TextStyle(color:Colors.white,fontSize:16),
        textCapitalization:TextCapitalization.words,
        decoration:InputDecoration(hintText:'Your first name',hintStyle:TextStyle(color:Colors.white.withOpacity(0.5)),
          filled:true,fillColor:Colors.white.withOpacity(0.15),border:OutlineInputBorder(
            borderRadius:BorderRadius.circular(AppRadius.md),borderSide:BorderSide.none),
          prefixIcon:Icon(Icons.person_outline,color:Colors.white.withOpacity(0.7)))),
    ]));
}

class _Page2 extends StatelessWidget {
  final int selected; final List<int> options; final ValueChanged<int> onSelect;
  const _Page2({required this.selected,required this.options,required this.onSelect});
  @override
  Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(horizontal:AppSpacing.xl),
    child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('🎯',style:TextStyle(fontSize:56)),
      const SizedBox(height:AppSpacing.lg),
      const Text('Set your daily\nfocus goal',style:TextStyle(fontSize:32,fontWeight:FontWeight.w800,color:Colors.white,height:1.2)),
      const SizedBox(height:AppSpacing.md),
      Text('How many minutes of focused time do you want each day?',style:TextStyle(fontSize:16,color:Colors.white.withOpacity(0.85),height:1.6)),
      const SizedBox(height:AppSpacing.xl),
      Wrap(spacing:AppSpacing.sm,runSpacing:AppSpacing.sm,children:options.map((m){
        final sel=m==selected;
        return GestureDetector(onTap:()=>onSelect(m),child:AnimatedContainer(duration:const Duration(milliseconds:200),
          padding:const EdgeInsets.symmetric(horizontal:AppSpacing.lg,vertical:AppSpacing.md),
          decoration:BoxDecoration(color:sel?Colors.white:Colors.white.withOpacity(0.15),
            borderRadius:BorderRadius.circular(AppRadius.lg),
            border:Border.all(color:sel?Colors.white:Colors.white.withOpacity(0.3))),
          child:Text('$m min',style:TextStyle(fontSize:15,fontWeight:FontWeight.w600,
            color:sel?AppColors.primary:Colors.white))));
      }).toList()),
    ]));
}

class _Page3 extends StatelessWidget {
  const _Page3();
  @override
  Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(horizontal:AppSpacing.xl),
    child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('🏆',style:TextStyle(fontSize:72)),
      const SizedBox(height:AppSpacing.lg),
      const Text("You're all set!",style:TextStyle(fontSize:36,fontWeight:FontWeight.w800,color:Colors.white)),
      const SizedBox(height:AppSpacing.md),
      ...[('🍅','Timed focus sessions to build concentration'),
          ('🔥','Streak counters that reward consistency'),
          ('🏅','Badges and points as you level up'),
          ('📊','Visual stats to track your progress'),
          ('🎵','Ambient sounds for deeper focus'),
          ('👥','Social challenge rooms with friends'),
      ].map((item)=>Padding(padding:const EdgeInsets.only(bottom:AppSpacing.md),
        child:Row(children:[Text(item.$1,style:const TextStyle(fontSize:24)),
          const SizedBox(width:AppSpacing.md),
          Expanded(child:Text(item.$2,style:TextStyle(fontSize:15,color:Colors.white.withOpacity(0.9),height:1.4)))]))),
    ]));
}
