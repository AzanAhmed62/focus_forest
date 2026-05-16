
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/focus_session/screens/focus_session_screen.dart';
import '../../features/stats/screens/stats_screen.dart';
import '../../features/rewards/screens/rewards_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/shop/screens/shop_screen.dart';
import '../../features/leaderboard/screens/leaderboard_screen.dart';
import '../../features/chain_mode/screens/chain_mode_screen.dart';
import '../../features/ambient_sound/screens/ambient_sound_screen.dart';
import '../../features/social/screens/social_rooms_screen.dart';
import '../../features/custom_challenge/screens/custom_challenge_screen.dart';
import '../../features/analytics/screens/analytics_screen.dart';
import '../../features/pro/screens/pro_screen.dart';
import '../../shared/providers/user_provider.dart';
import '../../shared/widgets/scaffold_with_nav.dart';

final appRouterProvider=Provider<GoRouter>((ref){
  final userState=ref.watch(userProvider);
  return GoRouter(
    initialLocation:'/home',
    redirect:(context,state){
      if(userState.isLoading)return null;
      final onboarded=userState.isOnboarded;
      final onboardingRoute=state.matchedLocation=='/onboarding';
      if(!onboarded&&!onboardingRoute)return'/onboarding';
      if(onboarded&&onboardingRoute)return'/home';
      return null;
    },
    routes:[
      GoRoute(path:'/onboarding',builder:(_,_)=>const OnboardingScreen()),
      GoRoute(path:'/focus',builder:(_,state){
        final extra=state.extra as Map<String,dynamic>?;
        return FocusSessionScreen(
          initialMinutes:extra?['minutes'] as int? ??25,
          initialType:extra?['type'] as String? ?? 'pomodoro');
      }),
      GoRoute(path:'/chain',    builder:(_,_)=>const ChainModeScreen()),
      GoRoute(path:'/pro',      builder:(_,_)=>const ProScreen()),
      GoRoute(path:'/sounds',   builder:(_,_)=>const AmbientSoundScreen()),
      GoRoute(path:'/social',   builder:(_,_)=>const SocialRoomsScreen()),
      GoRoute(path:'/analytics',builder:(_,_)=>const AnalyticsScreen()),
      GoRoute(path:'/custom-challenges',builder:(_,_)=>const CustomChallengeScreen()),
      ShellRoute(
        builder:(context,state,child)=>ScaffoldWithNav(location:state.matchedLocation, child:child),
        routes:[
          GoRoute(path:'/home',        builder:(_,_)=>const HomeScreen()),
          GoRoute(path:'/stats',       builder:(_,_)=>const StatsScreen()),
          GoRoute(path:'/leaderboard', builder:(_,_)=>const LeaderboardScreen()),
          GoRoute(path:'/rewards',     builder:(_,_)=>const RewardsScreen()),
          GoRoute(path:'/shop',        builder:(_,_)=>const ShopScreen()),
          GoRoute(path:'/settings',    builder:(_,_)=>const SettingsScreen()),
        ]),
    ]);
});
