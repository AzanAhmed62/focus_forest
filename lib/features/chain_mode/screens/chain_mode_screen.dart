import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/providers/chain_mode_provider.dart';
import '../../../shared/providers/challenge_provider.dart';
import '../../../shared/providers/weekly_challenge_provider.dart';
import '../../../shared/providers/user_provider.dart';
import '../../focus_session/widgets/circular_timer.dart';

class ChainModeScreen extends ConsumerWidget {
  const ChainModeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chainModeProvider);
    if (state.isComplete) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final total = ChainModeState.pomodoroMinutes * state.completedPomodoros;
        ref.read(challengeProvider.notifier).recordFocusSessionCompleted(total);
        ref
            .read(weeklyChallengeProvider.notifier)
            .recordProgress(
              minutes: total,
              sessions: state.completedPomodoros,
              streakDays: ref.read(userProvider).user?.currentStreak ?? 0,
            );
      });
    }
    return PopScope(
      canPop: !state.isRunning,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmAbort(context, ref);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pomodoro Chain'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              if (state.isRunning)
                _confirmAbort(context, ref);
              else {
                ref.read(chainModeProvider.notifier).reset();
                context.go('/home');
              }
            },
          ),
        ),
        body: state.phase == ChainPhase.idle
            ? _SetupView(
                onStart: (n) {
                  HapticFeedback.mediumImpact();
                  ref.read(chainModeProvider.notifier).startChain(pomodoros: n);
                },
              )
            : state.isComplete
            ? _CompleteView(
                state: state,
                onDone: () {
                  ref.read(chainModeProvider.notifier).reset();
                  context.go('/home');
                },
              )
            : _ActiveView(state: state, ref: ref),
      ),
    );
  }

  Future<void> _confirmAbort(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Abandon Chain?'),
        content: const Text(
          'Completed pomodoros are saved, but current session progress is lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Going'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Abandon'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      ref.read(chainModeProvider.notifier).abort();
      context.go('/home');
    }
  }
}

// ── Setup View ────────────────────────────────────────────────────────────────
class _SetupView extends StatefulWidget {
  final ValueChanged<int> onStart;
  const _SetupView({required this.onStart});
  @override
  State<_SetupView> createState() => _SetupViewState();
}

class _SetupViewState extends State<_SetupView> {
  int _count = 4;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalMins =
        _count * ChainModeState.pomodoroMinutes +
        (_count - 1) * ChainModeState.shortBreakMinutes +
        (_count ~/ ChainModeState.pomodorosBeforeLongBreak) *
            (ChainModeState.longBreakMinutes -
                ChainModeState.shortBreakMinutes);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🍅', style: TextStyle(fontSize: 80)),
          const SizedBox(height: AppSpacing.lg),
          Text('Pomodoro Chain', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Link multiple 25-min focus sessions with automatic breaks.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CountBtn(
                icon: Icons.remove,
                onTap: () => setState(() => _count = (_count - 1).clamp(1, 8)),
              ),
              const SizedBox(width: AppSpacing.xl),
              Column(
                children: [
                  Text(
                    '$_count',
                    style: TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Text(
                    'Pomodoros',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.55),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.xl),
              _CountBtn(
                icon: Icons.add,
                onTap: () => setState(() => _count = (_count + 1).clamp(1, 8)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              children: [
                Text(
                  '~$totalMins min total',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$_count × 25 min focus + ${_count - 1} breaks',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.55),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              '⭐ Earn up to ${AppPoints.forSession(25) * _count + AppPoints.forSession(25) * _count ~/ 2} pts + chain bonus!',
              style: const TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => widget.onStart(_count),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              child: Text(
                '🔗  Start Chain of $_count',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CountBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Theme.of(context).colorScheme.primary),
    ),
  );
}

// ── Active View ───────────────────────────────────────────────────────────────
class _ActiveView extends StatelessWidget {
  final ChainModeState state;
  final WidgetRef ref;
  const _ActiveView({required this.state, required this.ref});
  @override
  Widget build(BuildContext context) {
    final color = state.isOnBreak ? AppColors.accent : AppColors.primary;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        children: [
          // Dot progress
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(state.totalPomodoros, (i) {
              final done = i < state.completedPomodoros;
              final cur = i == state.completedPomodoros;
              return Container(
                width: 14,
                height: 14,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: done
                      ? AppColors.success
                      : cur
                      ? AppColors.primary
                      : AppColors.primary.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: cur
                      ? Border.all(color: AppColors.primary, width: 2)
                      : null,
                ),
                child: done
                    ? const Icon(Icons.check, color: Colors.white, size: 9)
                    : null,
              );
            }),
          ),
          const SizedBox(height: AppSpacing.md),
          // Phase chip
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              state.phaseLabel,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          CircularTimer(
            progress: state.phaseProgress,
            timeLabel: state.remainingLabel,
            statusLabel: state.isOnBreak ? 'Rest & recover' : 'Stay focused',
            color: color,
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CBtn(
                icon: state.isRunning
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                label: state.isRunning ? 'Pause' : 'Resume',
                color: color,
                large: true,
                onTap: () {
                  HapticFeedback.lightImpact();
                  state.isRunning
                      ? ref.read(chainModeProvider.notifier).pause()
                      : ref.read(chainModeProvider.notifier).resume();
                },
              ),
              if (state.isOnBreak) ...[
                const SizedBox(width: AppSpacing.lg),
                _CBtn(
                  icon: Icons.skip_next_rounded,
                  label: 'Skip Break',
                  color: AppColors.primary,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ref.read(chainModeProvider.notifier).skipBreak();
                  },
                ),
              ],
            ],
          ),
          if (state.totalPointsEarned > 0) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              '+${state.totalPointsEarned} pts earned so far',
              style: const TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool large;
  const _CBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.large = false,
  });
  @override
  Widget build(BuildContext context) {
    final sz = large ? 68.0 : 52.0;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: sz,
            height: sz,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.3), width: 2),
            ),
            child: Icon(icon, color: color, size: large ? 32 : 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Complete View ─────────────────────────────────────────────────────────────
class _CompleteView extends StatelessWidget {
  final ChainModeState state;
  final VoidCallback onDone;
  const _CompleteView({required this.state, required this.onDone});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = state.completedPomodoros * ChainModeState.pomodoroMinutes;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🏆', style: TextStyle(fontSize: 96)),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Chain Complete!',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: AppColors.gold,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'You crushed ${state.completedPomodoros} pomodoros ($total min)!',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.65),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: AppColors.gold.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('⭐', style: TextStyle(fontSize: 40)),
                  const SizedBox(width: AppSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '+${state.totalPointsEarned} pts (incl. chain bonus!)',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.gold,
                        ),
                      ),
                      Text(
                        '${state.completedPomodoros} sessions · $total min',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onDone,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Back to Home 🌿',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
