
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/providers/user_provider.dart';
import '../../../shared/models/user_model.dart';

class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider).user;
    if (user == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Rewards')),
      body: SingleChildScrollView(padding: const EdgeInsets.all(AppSpacing.md), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LevelCard(user: user),
          const SizedBox(height: AppSpacing.lg),
          _PointsCard(user: user),
          const SizedBox(height: AppSpacing.lg),
          Row(children: [
            Text('Badges', style: theme.textTheme.titleMedium),
            const SizedBox(width: AppSpacing.sm),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(AppRadius.full)),
              child: Text('${user.earnedBadgeIds.length}/${BadgeDefinitions.all.length}',
                style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600))),
          ]),
          const SizedBox(height: AppSpacing.sm),
          _BadgeGrid(earned: user.earnedBadgeIds),
          const SizedBox(height: AppSpacing.lg),
          Text('Next Milestones', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          _MilestonesCard(user: user),
          const SizedBox(height: AppSpacing.xl),
        ])));
  }
}

class _LevelCard extends StatelessWidget {
  final UserModel user;
  const _LevelCard({required this.user});
  String _title(int lvl) {
    if (lvl >= 20) return '🌳 Grand Master';
    if (lvl >= 15) return '🌲 Elite Focuser';
    if (lvl >= 10) return '🌿 Focus Pro';
    if (lvl >= 7)  return '🍃 Rising Star';
    if (lvl >= 5)  return '🌱 Improving';
    if (lvl >= 3)  return '🌿 Growing';
    return '🌱 Seedling';
  }
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF1A237E), Color(0xFF283593)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(AppRadius.xl)),
    child: Row(children: [
      Container(width: 80, height: 80,
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.3), width: 2)),
        child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('LVL', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w700)),
          Text('${user.level}', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
        ]))),
      const SizedBox(width: AppSpacing.lg),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_title(user.level), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('${user.xp} / ${user.xpForNextLevel} XP to Level ${user.level + 1}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
        const SizedBox(height: AppSpacing.sm),
        LinearPercentIndicator(percent: user.levelProgress, lineHeight: 8, padding: EdgeInsets.zero,
          backgroundColor: Colors.white.withOpacity(0.2), progressColor: AppColors.goldLight,
          barRadius: const Radius.circular(AppRadius.full), animation: true, animationDuration: 800),
      ])),
    ]));
}

class _PointsCard extends StatelessWidget {
  final UserModel user;
  const _PointsCard({required this.user});
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Row(children: [
    const Text('⭐', style: TextStyle(fontSize: 42)),
    const SizedBox(width: AppSpacing.md),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${user.totalPoints}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.gold)),
      Text('Total Points', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55))),
    ]),
    const Spacer(),
    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Text('${user.totalSessionsCompleted}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.primary)),
      Text('Sessions', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55))),
    ]),
  ])));
}

class _BadgeGrid extends StatelessWidget {
  final List<String> earned;
  const _BadgeGrid({required this.earned});
  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: AppSpacing.sm, mainAxisSpacing: AppSpacing.sm, childAspectRatio: 0.85),
    itemCount: BadgeDefinitions.all.length,
    itemBuilder: (ctx, i) {
      final b = BadgeDefinitions.all[i];
      final isEarned = earned.contains(b['id']);
      final theme = Theme.of(context);
      return GestureDetector(
        onTap: () => showDialog(context: context, builder: (_) => AlertDialog(
          title: Text('${b['icon']}  ${b['name']}'), content: Text(b['description'] as String),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Got it'))])),
        child: Card(child: Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.sm), child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(b['icon'] as String, style: TextStyle(fontSize: 36, color: isEarned ? null : null)),
            const SizedBox(height: 6),
            Text(b['name'] as String, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 11,
                color: isEarned ? theme.colorScheme.onSurface : theme.colorScheme.onSurface.withOpacity(0.35))),
            if (isEarned) ...[const SizedBox(height: 3),
              Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: Color(b['color'] as int)))],
          ]))));
    });
}

class _MilestonesCard extends StatelessWidget {
  final UserModel user;
  const _MilestonesCard({required this.user});
  int _next(int cur, List<int> ms) {
    for (final m in ms) { if (cur < m) return m; }
    return ms.last * 2;
  }
  @override
  Widget build(BuildContext context) {
    final ms = [
      ('🔥', 'Next streak milestone', user.currentStreak, _next(user.currentStreak, [3,7,14,30,60,100])),
      ('🍅', 'Sessions to next badge', user.totalSessionsCompleted, _next(user.totalSessionsCompleted, [1,10,25,50,100,200])),
      ('⏱', 'Focus hours goal', user.totalFocusMinutes~/60, _next(user.totalFocusMinutes~/60, [1,5,10,25,50,100])),
    ];
    return Card(child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Column(
      children: ms.map((m) {
        final (icon, label, cur, target) = m;
        final prog = target == 0 ? 1.0 : (cur / target).clamp(0.0, 1.0);
        return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text(icon, style: const TextStyle(fontSize: 18)), const SizedBox(width: AppSpacing.sm),
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              const Spacer(),
              Text('$cur / $target', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 6),
            LinearPercentIndicator(percent: prog, lineHeight: 6, padding: EdgeInsets.zero,
              backgroundColor: AppColors.primary.withOpacity(0.1), progressColor: AppColors.primary,
              barRadius: const Radius.circular(AppRadius.full)),
          ]));
      }).toList())));
  }
}
