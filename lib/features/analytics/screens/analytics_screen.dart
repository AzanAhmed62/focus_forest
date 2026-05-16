
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/providers/stats_provider.dart';
import '../../../shared/providers/user_provider.dart';
import '../../../shared/providers/subscription_provider.dart';
import '../../../shared/models/daily_stats_model.dart';
import '../../../shared/models/focus_session_model.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});
  @override ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  @override void initState() { super.initState(); _tabs = TabController(length: 3, vsync: this); }
  @override void dispose() { _tabs.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(statsProvider);
    final user  = ref.watch(userProvider).user;
    final isPro = ref.watch(subscriptionProvider).isPro;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Advanced Analytics'),
        bottom: TabBar(controller: _tabs, labelColor: theme.colorScheme.primary,
          unselectedLabelColor: theme.colorScheme.onSurface.withOpacity(0.45),
          indicatorColor: theme.colorScheme.primary,
          tabs: const [Tab(text: 'Trends'), Tab(text: 'Patterns'), Tab(text: 'Records')])),
      body: stats.isLoading
        ? const Center(child: CircularProgressIndicator())
        : TabBarView(controller: _tabs, children: [
            _TrendsTab(stats: stats, isPro: isPro, onUpgrade: () => Navigator.pushNamed(context, '/pro')),
            _PatternsTab(sessions: stats.recentSessions, isPro: isPro, onUpgrade: () => Navigator.pushNamed(context, '/pro')),
            _RecordsTab(user: user, stats: stats),
          ]));
  }
}

// ═══════════════════════════════════════════════════
// TRENDS TAB
// ═══════════════════════════════════════════════════
class _TrendsTab extends StatefulWidget {
  final StatsState stats; final bool isPro; final VoidCallback onUpgrade;
  const _TrendsTab({required this.stats, required this.isPro, required this.onUpgrade});
  @override State<_TrendsTab> createState() => _TrendsTabState();
}

class _TrendsTabState extends State<_TrendsTab> {
  bool _show30 = false;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = _show30 ? 30 : 7;
    final now = DateTime.now();
    final list = List.generate(days, (i) {
      final d = now.subtract(Duration(days: days - 1 - i));
      final k = DailyStatsModel.keyForDate(d);
      return widget.stats.allStatsMap[k] ?? DailyStatsModel.empty(k);
    });
    final total = list.fold(0, (s, e) => s + e.focusMinutes);
    final avg = days > 0 ? total ~/ days : 0;
    final active = list.where((s) => s.focusMinutes > 0).length;
    final consistency = days > 0 ? active * 100 ~/ days : 0;
    final maxY = list.isEmpty ? 60.0 : list.map((s) => s.focusMinutes).reduce((a, b) => a > b ? a : b).toDouble();

    return SingleChildScrollView(padding: const EdgeInsets.all(AppSpacing.md), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _ToggleChip(label: '7 Days', selected: !_show30, onTap: () => setState(() => _show30 = false)),
          const SizedBox(width: AppSpacing.sm),
          _ToggleChip(label: '30 Days', selected: _show30, locked: !widget.isPro,
            onTap: () { if (!widget.isPro) { widget.onUpgrade(); return; } setState(() => _show30 = true); }),
        ]),
        const SizedBox(height: AppSpacing.md),
        Row(children: [
          _Kpi(emoji: '⏱', value: _fmt(total), label: 'Total', color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          _Kpi(emoji: '📅', value: '$avg min', label: 'Daily Avg', color: AppColors.accent),
          const SizedBox(width: AppSpacing.sm),
          _Kpi(emoji: '📊', value: '$consistency%', label: 'Consistency', color: AppColors.gold),
        ]),
        const SizedBox(height: AppSpacing.lg),
        Text('Daily Focus Minutes', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Card(child: Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
          child: SizedBox(height: 200, child: _LineChart(stats: list, maxY: maxY)))),
        const SizedBox(height: AppSpacing.lg),
        _TrendCard(list: list, days: days),
        const SizedBox(height: AppSpacing.lg),
        Text('Day of Week Breakdown', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        _DowBreakdown(statsMap: widget.stats.allStatsMap),
        const SizedBox(height: AppSpacing.xl),
      ]));
  }
  String _fmt(int m) { final h = m ~/ 60; final mn = m % 60; return h == 0 ? '${mn}m' : '${h}h ${mn}m'; }
}

class _ToggleChip extends StatelessWidget {
  final String label; final bool selected, locked; final VoidCallback onTap;
  const _ToggleChip({required this.label, required this.selected, this.locked=false, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(onTap: onTap, child: AnimatedContainer(duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      decoration: BoxDecoration(color: selected ? theme.colorScheme.primary : theme.colorScheme.primary.withOpacity(0.07), borderRadius: BorderRadius.circular(AppRadius.full)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: selected ? Colors.white : theme.colorScheme.primary)),
        if (locked) ...[const SizedBox(width: 4), const Icon(Icons.lock_rounded, size: 11, color: AppColors.gold)],
      ])));
  }
}

class _Kpi extends StatelessWidget {
  final String emoji, value, label; final Color color;
  const _Kpi({required this.emoji, required this.value, required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Expanded(child: Card(child: Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.sm),
    child: Column(children: [
      Text(emoji, style: const TextStyle(fontSize: 22)), const SizedBox(height: 4),
      Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
      Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)), textAlign: TextAlign.center),
    ]))));
}

class _LineChart extends StatelessWidget {
  final List<DailyStatsModel> stats; final double maxY;
  const _LineChart({required this.stats, required this.maxY});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); final c = theme.colorScheme.primary;
    final step = stats.length > 10 ? 5 : 1;
    return LineChart(LineChartData(
      minX: 0, maxX: (stats.length - 1).toDouble(), minY: 0, maxY: maxY == 0 ? 60 : maxY * 1.2,
      gridData: FlGridData(show: true, drawVerticalLine: false,
        getDrawingHorizontalLine: (_) => FlLine(color: theme.colorScheme.outlineVariant.withOpacity(0.2), strokeWidth: 1)),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, interval: step.toDouble(),
          getTitlesWidget: (x, _) {
            final i = x.toInt();
            if (i < 0 || i >= stats.length || i % step != 0) return const SizedBox();
            final p = stats[i].dateKey.split('-');
            if (p.length < 3) return const SizedBox();
            final d = DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
            return Text(DateFormat('d/M').format(d), style: TextStyle(fontSize: 9, color: theme.colorScheme.onSurface.withOpacity(0.4)));
          }))),
      lineBarsData: [LineChartBarData(
        spots: stats.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.focusMinutes.toDouble())).toList(),
        isCurved: true, color: c, barWidth: 2.5,
        dotData: FlDotData(show: true, getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(radius: 3, color: spot.y > 0 ? c : Colors.transparent, strokeWidth: 0)),
        belowBarData: BarAreaData(show: true, gradient: LinearGradient(colors: [c.withOpacity(0.2), c.withOpacity(0.0)], begin: Alignment.topCenter, end: Alignment.bottomCenter)))],
      lineTouchData: LineTouchData(touchTooltipData: LineTouchTooltipData(
        getTooltipItems: (spots) => spots.map((s) => LineTooltipItem('${s.y.toInt()} min', const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))).toList()))));
  }
}

class _TrendCard extends StatelessWidget {
  final List<DailyStatsModel> list; final int days;
  const _TrendCard({required this.list, required this.days});
  @override
  Widget build(BuildContext context) {
    final half = days ~/ 2;
    final first  = list.take(half).fold(0, (s, e) => s + e.focusMinutes);
    final second = list.skip(half).fold(0, (s, e) => s + e.focusMinutes);
    final diff = second - first;
    final pct = first > 0 ? ((diff / first) * 100).round() : 0;
    final up = diff >= 0;
    return Card(child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Row(children: [
      Text(up ? '📈' : '📉', style: const TextStyle(fontSize: 32)), const SizedBox(width: AppSpacing.md),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(up ? 'Focus time is up ${pct.abs()}% this period!' : 'Focus time dropped ${pct.abs()}% this period.',
          style: Theme.of(context).textTheme.titleSmall),
        Text(up ? 'Excellent momentum. Keep the streak going!' : 'Try starting each day with a quick 10-min session.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55))),
      ])),
    ])));
  }
}

class _DowBreakdown extends StatelessWidget {
  final Map<String, DailyStatsModel> statsMap;
  const _DowBreakdown({required this.statsMap});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totals = List.filled(7, 0); final counts = List.filled(7, 0);
    final now = DateTime.now();
    for (int i = 0; i < 90; i++) {
      final d = now.subtract(Duration(days: i));
      final s = statsMap[DailyStatsModel.keyForDate(d)];
      if (s != null && s.focusMinutes > 0) { totals[d.weekday-1] += s.focusMinutes; counts[d.weekday-1]++; }
    }
    final avgs = List.generate(7, (i) => counts[i] > 0 ? totals[i] ~/ counts[i] : 0);
    final maxAvg = avgs.reduce((a, b) => a > b ? a : b);
    const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    return Card(child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Column(children: List.generate(7, (i) {
      final pct = maxAvg > 0 ? avgs[i] / maxAvg : 0.0;
      return Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
        SizedBox(width: 32, child: Text(days[i], style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5), fontSize: 11))),
        Expanded(child: LinearPercentIndicator(percent: pct.toDouble(), lineHeight: 10, padding: EdgeInsets.zero,
          backgroundColor: theme.colorScheme.primary.withOpacity(0.07), progressColor: theme.colorScheme.primary,
          barRadius: const Radius.circular(AppRadius.full), animation: true, animationDuration: 600)),
        const SizedBox(width: 8),
        SizedBox(width: 42, child: Text(avgs[i] > 0 ? '${avgs[i]}m' : '—',
          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: avgs[i] == maxAvg && maxAvg > 0 ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.55)), textAlign: TextAlign.right)),
      ]));
    }))));
  }
}

// ═══════════════════════════════════════════════════
// PATTERNS TAB (Pro-gated)
// ═══════════════════════════════════════════════════
class _PatternsTab extends StatelessWidget {
  final List<FocusSessionModel> sessions; final bool isPro; final VoidCallback onUpgrade;
  const _PatternsTab({required this.sessions, required this.isPro, required this.onUpgrade});
  @override
  Widget build(BuildContext context) {
    if (!isPro) return Center(child: Padding(padding: const EdgeInsets.all(AppSpacing.xl), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('✨', style: TextStyle(fontSize: 64)), const SizedBox(height: AppSpacing.lg),
      Text('Time-of-Day Patterns', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: AppSpacing.sm),
      Text('See exactly when you focus best — morning, afternoon, or night. Available with Focus Forest Pro.',
        textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
      const SizedBox(height: AppSpacing.xl),
      ElevatedButton(onPressed: onUpgrade, child: const Text('Upgrade to Pro ✨')),
    ])));
    final hourMins = List.filled(24, 0);
    for (final s in sessions) { if (s.isCompleted) hourMins[s.startedAt.hour] += s.durationMinutes; }
    final maxMins = hourMins.reduce((a, b) => a > b ? a : b);
    final peakHour = hourMins.indexOf(maxMins);
    return SingleChildScrollView(padding: const EdgeInsets.all(AppSpacing.md), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        _PeakCard(peakHour: peakHour, peakMins: maxMins),
        const SizedBox(height: AppSpacing.lg),
        Text('Focus by Hour', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        _HeatmapCard(hourMins: hourMins, maxMins: maxMins),
        const SizedBox(height: AppSpacing.lg),
        _TypeBreakdown(sessions: sessions),
        const SizedBox(height: AppSpacing.xl),
      ]));
  }
}

class _PeakCard extends StatelessWidget {
  final int peakHour, peakMins;
  const _PeakCard({required this.peakHour, required this.peakMins});
  String _label(int h) { final p = h < 12 ? 'AM' : 'PM'; final hr = h == 0 ? 12 : h > 12 ? h - 12 : h; return '$hr:00 $p'; }
  String _emoji(int h) { if (h >= 5 && h < 12) return '🌅'; if (h >= 12 && h < 17) return '☀️'; if (h >= 17 && h < 21) return '🌆'; return '🌙'; }
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (peakMins == 0) return Card(child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Text('Complete sessions to see your peak focus time.', style: theme.textTheme.bodyMedium)));
    return Card(child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Row(children: [
      Text(_emoji(peakHour), style: const TextStyle(fontSize: 40)), const SizedBox(width: AppSpacing.md),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Peak focus time', style: theme.textTheme.titleSmall),
        Text(_label(peakHour), style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: theme.colorScheme.primary)),
        Text('$peakMins total minutes at this hour', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.55))),
      ]),
    ])));
  }
}

class _HeatmapCard extends StatelessWidget {
  final List<int> hourMins; final int maxMins;
  const _HeatmapCard({required this.hourMins, required this.maxMins});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Column(children: List.generate(4, (row) {
      final startH = row * 6;
      return Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
        SizedBox(width: 36, child: Text('${startH.toString().padLeft(2,'0')}h', style: theme.textTheme.bodySmall?.copyWith(fontSize: 10, color: theme.colorScheme.onSurface.withOpacity(0.4)))),
        ...List.generate(6, (col) {
          final h = startH + col;
          final mins = h < hourMins.length ? hourMins[h] : 0;
          final intensity = maxMins > 0 ? mins / maxMins : 0.0;
          return Expanded(child: Tooltip(message: '${h.toString().padLeft(2,'0')}:00 — $mins min',
            child: Container(height: 28, margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.08 + intensity * 0.85), borderRadius: BorderRadius.circular(4)))));
        }),
      ]));
    }))));
  }
}

class _TypeBreakdown extends StatelessWidget {
  final List<FocusSessionModel> sessions;
  const _TypeBreakdown({required this.sessions});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final counts = <SessionType, int>{}; final mins = <SessionType, int>{};
    for (final s in sessions.where((s) => s.isCompleted)) { counts[s.type] = (counts[s.type] ?? 0) + 1; mins[s.type] = (mins[s.type] ?? 0) + s.durationMinutes; }
    if (counts.isEmpty) return const SizedBox.shrink();
    return Card(child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Session Types', style: theme.textTheme.titleSmall), const SizedBox(height: AppSpacing.md),
      ...SessionType.values.map((t) {
        final c = counts[t] ?? 0; final m = mins[t] ?? 0;
        if (c == 0) return const SizedBox.shrink();
        return Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
          Text(t.emoji, style: const TextStyle(fontSize: 18)), const SizedBox(width: 8),
          Expanded(child: Text(t.label, style: theme.textTheme.bodyMedium)),
          Text('$c sessions · ${m}min', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.55))),
        ]));
      }),
    ])));
  }
}

// ═══════════════════════════════════════════════════
// RECORDS TAB
// ═══════════════════════════════════════════════════
class _RecordsTab extends StatelessWidget {
  final dynamic user; final StatsState stats;
  const _RecordsTab({required this.user, required this.stats});
  @override
  Widget build(BuildContext context) {
    if (user == null) return const SizedBox.shrink();
    DailyStatsModel? bestDay;
    for (final s in stats.allStatsMap.values) {
      if (bestDay == null || s.focusMinutes > bestDay.focusMinutes) bestDay = s;
    }
    final completed = stats.recentSessions.where((s) => s.isCompleted).toList();
    final longest = completed.isEmpty ? null : completed.reduce((a, b) => a.durationMinutes > b.durationMinutes ? a : b);
    return SingleChildScrollView(padding: const EdgeInsets.all(AppSpacing.md), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Personal Records 🏆', style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: AppSpacing.md),
        _RecordCard(emoji: '🔥', title: 'Longest Streak', value: '${user.longestStreak} days', subtitle: 'Current: ${user.currentStreak} days', color: AppColors.streakFire),
        if (bestDay != null && bestDay.focusMinutes > 0)
          _RecordCard(emoji: '⏱', title: 'Best Single Day', value: '${bestDay.focusMinutes} min', subtitle: bestDay.dateKey, color: AppColors.primary),
        if (longest != null)
          _RecordCard(emoji: '🧠', title: 'Longest Session', value: '${longest.durationMinutes} min', subtitle: longest.type.label, color: AppColors.accent),
        _RecordCard(emoji: '⭐', title: 'Total Points', value: '${user.totalPoints}', subtitle: 'Level ${user.level}', color: AppColors.gold),
        _RecordCard(emoji: '🏅', title: 'Badges Earned', value: '${user.earnedBadgeIds.length} / ${BadgeDefinitions.all.length}', subtitle: 'Keep focusing to unlock more', color: const Color(0xFF9C27B0)),
        _RecordCard(emoji: '🍅', title: 'Total Sessions', value: '${user.totalSessionsCompleted}', subtitle: '${user.totalFocusMinutes ~/ 60}h ${user.totalFocusMinutes % 60}m total focus', color: AppColors.error),
        const SizedBox(height: AppSpacing.xl),
      ]));
  }
}

class _RecordCard extends StatelessWidget {
  final String emoji, title, value, subtitle; final Color color;
  const _RecordCard({required this.emoji, required this.title, required this.value, required this.subtitle, required this.color});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(margin: const EdgeInsets.only(bottom: AppSpacing.sm), child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Row(children: [
      Container(width: 52, height: 52, decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(AppRadius.md)),
        child: Center(child: Text(emoji, style: const TextStyle(fontSize: 26)))),
      const SizedBox(width: AppSpacing.md),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.55))),
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
        Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.45))),
      ])),
    ])));
  }
}
