import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/providers/stats_provider.dart';
import '../../../shared/providers/user_provider.dart';
import '../../../shared/models/daily_stats_model.dart';
import '../../../shared/models/focus_session_model.dart';
import '../widgets/streak_calendar.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});
  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(statsProvider);
    final user = ref.watch(userProvider).user;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Stats'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(statsProvider.notifier).refresh(),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: theme.colorScheme.onSurface.withOpacity(0.45),
          indicatorColor: theme.colorScheme.primary,
          tabs: const [
            Tab(icon: Icon(Icons.bar_chart_rounded), text: 'Overview'),
            Tab(icon: Icon(Icons.calendar_month_rounded), text: 'Calendar'),
          ],
        ),
      ),
      body: stats.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabs,
              children: [
                _OverviewTab(stats: stats, user: user),
                _CalendarTab(statsMap: stats.allStatsMap),
              ],
            ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final StatsState stats;
  final dynamic user;
  const _OverviewTab({required this.stats, required this.user});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _SCard(
                icon: '⏱',
                value: _fmt(stats.totalWeeklyMinutes),
                label: 'Focus Time',
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              _SCard(
                icon: '🍅',
                value: '${stats.totalWeeklySessions}',
                label: 'Sessions',
                color: AppColors.accent,
              ),
              const SizedBox(width: AppSpacing.sm),
              _SCard(
                icon: '🏅',
                value: '${stats.totalWeeklyChallenges}',
                label: 'Challenges',
                color: AppColors.gold,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Focus Minutes — Last 7 Days',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SizedBox(
                height: 200,
                child: _BarChart(stats: stats.weeklyStats.reversed.toList()),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (user != null) ...[
            Text('All Time', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            _LifetimeCard(user: user),
            const SizedBox(height: AppSpacing.lg),
          ],
          Text('Recent Sessions', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          if (stats.recentSessions.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  children: [
                    const Text('🍅', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'No sessions yet. Start your first!',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...stats.recentSessions
                .take(10)
                .map((s) => _SessionTile(session: s)),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  String _fmt(int m) {
    final h = m ~/ 60;
    final mn = m % 60;
    return h == 0 ? '${mn}m' : '${h}h ${mn}m';
  }
}

class _CalendarTab extends StatelessWidget {
  final Map<String, DailyStatsModel> statsMap;
  const _CalendarTab({required this.statsMap});
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    int active = 0, total = 0;
    for (int i = 0; i < 30; i++) {
      final d = now.subtract(Duration(days: i));
      final s = statsMap[DailyStatsModel.keyForDate(d)];
      if (s != null && s.focusMinutes > 0) {
        active++;
        total += s.focusMinutes;
      }
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          StreakCalendarWidget(statsMap: statsMap),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Last 30 Days',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      _StatBox(
                        emoji: '📅',
                        value: '$active',
                        label: 'Active days',
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _StatBox(
                        emoji: '⏱',
                        value: '${total ~/ 60}h',
                        label: 'Total focus',
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _StatBox(
                        emoji: '📊',
                        value: '${active * 100 ~/ 30}%',
                        label: 'Consistency',
                        color: AppColors.gold,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String emoji, value, label;
  final Color color;
  const _StatBox({
    required this.emoji,
    required this.value,
    required this.label,
    required this.color,
  });
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.md,
        horizontal: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 10,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

class _SCard extends StatelessWidget {
  final String icon, value, label;
  final Color color;
  const _SCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });
  @override
  Widget build(BuildContext context) => Expanded(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.sm,
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ],
        ),
      ),
    ),
  );
}

class _LifetimeCard extends StatelessWidget {
  final dynamic user;
  const _LifetimeCard({required this.user});
  @override
  Widget build(BuildContext context) {
    final hrs = user.totalFocusMinutes ~/ 60;
    final mins = user.totalFocusMinutes % 60;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            _Row('Total Focus Time', '${hrs}h ${mins}m'),
            _Row('Total Sessions', '${user.totalSessionsCompleted}'),
            _Row('Total Challenges', '${user.totalChallengesCompleted}'),
            _Row('Longest Streak', '${user.longestStreak} days'),
            _Row('Total Points', '${user.totalPoints}'),
            _Row('Current Level', 'Level ${user.level}'),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label, value;
  const _Row(this.label, this.value);
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  final FocusSessionModel session;
  const _SessionTile({required this.session});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Center(
            child: Text(
              session.type.emoji,
              style: const TextStyle(fontSize: 20),
            ),
          ),
        ),
        title: Text(
          '${session.type.label} · ${session.durationMinutes} min',
          style: theme.textTheme.titleSmall,
        ),
        subtitle: Text(
          DateFormat('MMM d, h:mm a').format(session.startedAt),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.gold.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Text(
            '+${session.pointsEarned} pts',
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 2,
        ),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  final List<DailyStatsModel> stats;
  const _BarChart({required this.stats});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxY = stats.isEmpty
        ? 60.0
        : stats
              .map((s) => s.focusMinutes)
              .reduce((a, b) => a > b ? a : b)
              .toDouble();
    return BarChart(
      BarChartData(
        maxY: maxY == 0 ? 60 : maxY * 1.2,
        barGroups: List.generate(
          stats.length,
          (i) => BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: stats[i].focusMinutes.toDouble(),
                color: stats[i].focusMinutes > 0
                    ? theme.colorScheme.primary
                    : theme.colorScheme.primary.withOpacity(0.12),
                width: 22,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: maxY == 0 ? 60 : maxY * 1.2,
                  color: theme.colorScheme.primary.withOpacity(0.04),
                ),
              ),
            ],
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= stats.length) return const SizedBox();
                final p = stats[i].dateKey.split('-');
                if (p.length < 3) return const SizedBox();
                try {
                  final d = DateTime(
                    int.parse(p[0]),
                    int.parse(p[1]),
                    int.parse(p[2]),
                  );
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      DateFormat('E').format(d).substring(0, 2),
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurface.withOpacity(0.5),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                } catch (e) {
                  return const SizedBox();
                }
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: theme.colorScheme.outlineVariant.withOpacity(0.25),
            strokeWidth: 1,
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (_, __, rod, ___) => BarTooltipItem(
              '${rod.toY.toInt()} min',
              const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}
