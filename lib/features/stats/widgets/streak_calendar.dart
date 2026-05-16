
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/models/daily_stats_model.dart';

class StreakCalendarWidget extends StatefulWidget {
  final Map<String, DailyStatsModel> statsMap;
  const StreakCalendarWidget({super.key, required this.statsMap});
  @override State<StreakCalendarWidget> createState() => _StreakCalendarWidgetState();
}

class _StreakCalendarWidgetState extends State<StreakCalendarWidget> {
  DateTime _focused = DateTime.now();
  DateTime? _selected;

  int _mins(DateTime d) {
    final k = DailyStatsModel.keyForDate(d);
    return widget.statsMap[k]?.focusMinutes ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(child: Padding(padding: const EdgeInsets.all(AppSpacing.sm), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
          child: Text('Focus Calendar', style: theme.textTheme.titleMedium)),
        TableCalendar(
          firstDay: DateTime.now().subtract(const Duration(days: 365)),
          lastDay: DateTime.now(),
          focusedDay: _focused,
          selectedDayPredicate: (d) => isSameDay(_selected, d),
          onDaySelected: (sel, foc) => setState(() { _selected = sel; _focused = foc; }),
          onPageChanged: (foc) => setState(() => _focused = foc),
          calendarFormat: CalendarFormat.month,
          availableCalendarFormats: const {CalendarFormat.month: 'Month'},
          headerStyle: HeaderStyle(
            titleCentered: true, formatButtonVisible: false,
            titleTextStyle: theme.textTheme.titleSmall!,
            leftChevronIcon: Icon(Icons.chevron_left, color: theme.colorScheme.primary),
            rightChevronIcon: Icon(Icons.chevron_right, color: theme.colorScheme.primary)),
          daysOfWeekStyle: DaysOfWeekStyle(
            weekdayStyle: theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.55), fontSize: 11),
            weekendStyle: theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.4), fontSize: 11)),
          calendarBuilders: CalendarBuilders(
            defaultBuilder: (ctx, d, _) => _DayCell(day: d, minutes: _mins(d)),
            todayBuilder: (ctx, d, _) => _DayCell(day: d, minutes: _mins(d), isToday: true),
            selectedBuilder: (ctx, d, _) => _DayCell(day: d, minutes: _mins(d), isSelected: true),
            outsideBuilder: (ctx, d, _) => const SizedBox.shrink())),
        Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Row(children: [
            Text('Less', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.4), fontSize: 10)),
            const SizedBox(width: 4),
            ...[0.15, 0.35, 0.6, 0.85, 1.0].map((o) => Container(
              width: 12, height: 12, margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(o), borderRadius: BorderRadius.circular(3)))),
            const SizedBox(width: 4),
            Text('More', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.4), fontSize: 10)),
          ])),
        if (_selected != null) ...[
          const Divider(height: 1),
          Padding(padding: const EdgeInsets.all(AppSpacing.md), child: _SelectedDetail(
            day: _selected!, stats: widget.statsMap[DailyStatsModel.keyForDate(_selected!)])),
        ],
      ])));
  }
}

class _DayCell extends StatelessWidget {
  final DateTime day; final int minutes; final bool isToday, isSelected;
  const _DayCell({required this.day, required this.minutes, this.isToday=false, this.isSelected=false});

  Color _bg() {
    if (minutes == 0) return Colors.transparent;
    if (minutes < 20) return AppColors.primary.withOpacity(0.2);
    if (minutes < 45) return AppColors.primary.withOpacity(0.45);
    if (minutes < 90) return AppColors.primary.withOpacity(0.7);
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = minutes >= 45 ? Colors.white : theme.colorScheme.onSurface;
    return Container(
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: _bg(), shape: BoxShape.circle,
        border: isToday ? Border.all(color: theme.colorScheme.primary, width: 2)
          : isSelected ? Border.all(color: theme.colorScheme.primary.withOpacity(0.5), width: 2) : null),
      child: Center(child: Text('${day.day}', style: TextStyle(fontSize: 12,
        fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
        color: isToday && minutes == 0 ? theme.colorScheme.primary : textColor))));
  }
}

class _SelectedDetail extends StatelessWidget {
  final DateTime day; final DailyStatsModel? stats;
  const _SelectedDetail({required this.day, this.stats});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final has = stats != null && stats!.focusMinutes > 0;
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return Row(children: [
      Text('${months[day.month-1]} ${day.day}', style: theme.textTheme.titleSmall),
      const Spacer(),
      if (has) ...[
        _Chip('⏱ ${stats!.focusMinutes} min'),
        const SizedBox(width: 6),
        _Chip('🍅 ${stats!.sessionsCompleted}'),
        const SizedBox(width: 6),
        _Chip('⭐ ${stats!.pointsEarned}'),
      ] else Text('No sessions', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.4))),
    ]);
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip(this.label);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(AppRadius.full)),
    child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)));
}
