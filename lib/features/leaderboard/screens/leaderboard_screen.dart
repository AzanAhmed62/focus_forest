
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/providers/leaderboard_provider.dart';
import '../../../shared/models/leaderboard_model.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(leaderboardProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard'),
        actions: [IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: () => ref.read(leaderboardProvider.notifier).refresh())]),
      body: state.isLoading
        ? const Center(child: CircularProgressIndicator())
        : Column(children: [
            _SortBar(current: state.sortBy, onChanged: (s) => ref.read(leaderboardProvider.notifier).setSort(s)),
            if (state.currentUserRank > 0) _RankBanner(rank: state.currentUserRank),
            Expanded(child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
              itemCount: state.sorted.length,
              itemBuilder: (_, i) => _LeaderboardTile(rank: i + 1, entry: state.sorted[i], sortBy: state.sortBy))),
            SafeArea(top: false, child: Container(
              margin: const EdgeInsets.all(AppSpacing.md),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.5))),
              child: Row(children: [
                const Text('👥', style: TextStyle(fontSize: 28)), const SizedBox(width: AppSpacing.md),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Challenge a friend', style: theme.textTheme.titleSmall),
                  Text('Real-time sync coming in v2.0', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5))),
                ])),
                OutlinedButton(onPressed: () {}, child: const Text('Invite')),
              ]))),
          ]));
  }
}

class _SortBar extends StatelessWidget {
  final LeaderboardSort current; final ValueChanged<LeaderboardSort> onChanged;
  const _SortBar({required this.current, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    const opts = [(LeaderboardSort.points,'⭐ Points'),(LeaderboardSort.streak,'🔥 Streak'),(LeaderboardSort.focusTime,'⏱ Focus Time')];
    return Container(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(children: opts.map((opt) {
        final (sort, label) = opt; final sel = current == sort;
        return Expanded(child: GestureDetector(onTap: () => onChanged(sort), child: AnimatedContainer(
          duration: const Duration(milliseconds: 180), margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(color: sel ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.primary.withOpacity(0.07), borderRadius: BorderRadius.circular(AppRadius.lg)),
          child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? Colors.white : Theme.of(context).colorScheme.primary)))));
      }).toList()));
  }
}

class _RankBanner extends StatelessWidget {
  final int rank;
  const _RankBanner({required this.rank});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final medal = rank == 1 ? '🥇' : rank == 2 ? '🥈' : rank == 3 ? '🥉' : '🏅';
    return Container(margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      decoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.25))),
      child: Row(children: [
        Text(medal, style: const TextStyle(fontSize: 22)), const SizedBox(width: AppSpacing.sm),
        Text('You\'re ranked #$rank', style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
        const Spacer(),
        Text(rank <= 3 ? 'Top performer! 🎉' : 'Keep going! 💪',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary.withOpacity(0.7))),
      ]));
  }
}

class _LeaderboardTile extends StatelessWidget {
  final int rank; final LeaderboardEntry entry; final LeaderboardSort sortBy;
  const _LeaderboardTile({required this.rank, required this.entry, required this.sortBy});

  String _stat() {
    switch (sortBy) {
      case LeaderboardSort.points: return '${entry.totalPoints} pts';
      case LeaderboardSort.streak: return '${entry.currentStreak}d streak';
      case LeaderboardSort.focusTime: final h = entry.totalFocusMinutes ~/ 60; final m = entry.totalFocusMinutes % 60; return '${h}h ${m}m';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); final isUser = entry.isCurrentUser;
    return Container(margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: isUser ? theme.colorScheme.primary.withOpacity(0.07) : theme.cardTheme.color,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: isUser ? Border.all(color: theme.colorScheme.primary.withOpacity(0.4), width: 1.5) : null),
      child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
        leading: Row(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(width: 28, child: rank <= 3
            ? Text(rank == 1 ? '🥇' : rank == 2 ? '🥈' : '🥉', style: const TextStyle(fontSize: 20), textAlign: TextAlign.center)
            : Text('#$rank', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.45), fontWeight: FontWeight.w700), textAlign: TextAlign.center)),
          const SizedBox(width: 8),
          Container(width: 42, height: 42, decoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.1), shape: BoxShape.circle),
            child: Center(child: Text(entry.avatarEmoji, style: const TextStyle(fontSize: 20)))),
        ]),
        title: Row(children: [
          Text(entry.name, style: theme.textTheme.titleSmall?.copyWith(color: isUser ? theme.colorScheme.primary : null)),
          if (isUser) ...[const SizedBox(width: 6), Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.15), borderRadius: BorderRadius.circular(AppRadius.full)),
            child: Text('You', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: theme.colorScheme.primary)))],
        ]),
        subtitle: Text('Level ${entry.level} · ${entry.currentStreak}🔥',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5))),
        trailing: Text(_stat(), style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700))));
  }
}
