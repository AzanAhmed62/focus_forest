
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/models/social_room_model.dart';
import '../../../shared/providers/social_room_provider.dart';

class SocialRoomsScreen extends ConsumerWidget {
  const SocialRoomsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(socialRoomProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Challenge Rooms'),
        actions: [IconButton(icon: const Icon(Icons.add_rounded), onPressed: () => _showCreate(context, ref))]),
      body: Column(children: [
        _JoinBar(onJoin: (code) async {
          final room = await ref.read(socialRoomProvider.notifier).joinByCode(code);
          if (room != null && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Joined "${room.name}"! 🎉'), backgroundColor: AppColors.success));
          }
        }),
        if (s.errorMessage != null)
          Container(margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(AppRadius.md)),
            child: Row(children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 16), const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(s.errorMessage!, style: const TextStyle(color: AppColors.error, fontSize: 13))),
              IconButton(icon: const Icon(Icons.close, size: 16), onPressed: () => ref.read(socialRoomProvider.notifier).clearError(),
                padding: EdgeInsets.zero, constraints: const BoxConstraints()),
            ])),
        Expanded(child: s.activeRooms.isEmpty
          ? _Empty(onCreate: () => _showCreate(context, ref))
          : ListView.builder(padding: const EdgeInsets.all(AppSpacing.md), itemCount: s.activeRooms.length,
              itemBuilder: (_, i) => _RoomCard(room: s.activeRooms[i]))),
      ]));
  }

  void _showCreate(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
      builder: (_) => _CreateSheet(onCreate: (name, emoji, type, target, days) async {
        Navigator.pop(context);
        final room = await ref.read(socialRoomProvider.notifier).createRoom(
          name: name, emoji: emoji, challengeType: type, targetValue: target, durationDays: days);
        if (context.mounted) _showCreatedDialog(context, room);
      }));
  }

  void _showCreatedDialog(BuildContext context, SocialRoom room) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text('${room.emoji} Room Created!'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Share this code with friends:'),
        const SizedBox(height: AppSpacing.md),
        GestureDetector(
          onTap: () { Clipboard.setData(ClipboardData(text: room.code)); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copied!'))); },
          child: Container(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(AppRadius.lg), border: Border.all(color: AppColors.primary.withOpacity(0.3))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(room.code, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 6, color: AppColors.primary)),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.copy_rounded, color: AppColors.primary, size: 18),
            ]))),
      ]),
      actions: [ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Got it!'))],
    ));
  }
}

class _JoinBar extends StatefulWidget {
  final ValueChanged<String> onJoin;
  const _JoinBar({required this.onJoin});
  @override State<_JoinBar> createState() => _JoinBarState();
}

class _JoinBarState extends State<_JoinBar> {
  final _ctrl = TextEditingController();
  @override void dispose() { _ctrl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Row(children: [
    Expanded(child: TextField(controller: _ctrl, textCapitalization: TextCapitalization.characters, maxLength: 6,
      buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
      decoration: InputDecoration(hintText: 'Enter 6-char room code', prefixIcon: const Icon(Icons.vpn_key_outlined),
        filled: true, fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md)))),
    const SizedBox(width: AppSpacing.sm),
    FilledButton(onPressed: () { if (_ctrl.text.trim().length == 6) { widget.onJoin(_ctrl.text.trim()); _ctrl.clear(); } }, child: const Text('Join')),
  ]));
}

class _RoomCard extends ConsumerWidget {
  final SocialRoom room;
  const _RoomCard({required this.room});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final sorted = [...room.members]..sort((a, b) => b.progressFor(room.challengeType, room.targetValue).compareTo(a.progressFor(room.challengeType, room.targetValue)));
    return Card(margin: const EdgeInsets.only(bottom: AppSpacing.md), child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(room.emoji, style: const TextStyle(fontSize: 28)), const SizedBox(width: AppSpacing.sm),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(room.name, style: theme.textTheme.titleSmall),
          Text(room.challengeLabel, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.55))),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${room.daysRemaining}d left', style: theme.textTheme.bodySmall?.copyWith(
            color: room.daysRemaining <= 2 ? AppColors.warning : theme.colorScheme.onSurface.withOpacity(0.5), fontWeight: FontWeight.w600)),
          GestureDetector(onTap: () { Clipboard.setData(ClipboardData(text: room.code)); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copied!'))); },
            child: Row(children: [
              Text(room.code, style: TextStyle(fontSize: 11, color: theme.colorScheme.primary, fontWeight: FontWeight.w700)),
              const SizedBox(width: 3), Icon(Icons.copy_rounded, size: 11, color: theme.colorScheme.primary),
            ])),
        ]),
      ]),
      const SizedBox(height: AppSpacing.md), const Divider(height: 1), const SizedBox(height: AppSpacing.md),
      ...sorted.asMap().entries.map((e) {
        final rank = e.key + 1; final m = e.value;
        final prog = m.progressFor(room.challengeType, room.targetValue);
        return Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
          SizedBox(width: 22, child: Text(rank <= 3 ? ['🥇','🥈','🥉'][rank-1] : '#$rank',
            style: TextStyle(fontSize: rank <= 3 ? 16 : 11, color: theme.colorScheme.onSurface.withOpacity(0.45)), textAlign: TextAlign.center)),
          const SizedBox(width: 8),
          Text(m.avatarEmoji, style: const TextStyle(fontSize: 18)), const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.isCurrentUser ? '${m.name} (You)' : m.name,
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: m.isCurrentUser ? FontWeight.w700 : FontWeight.w400, color: m.isCurrentUser ? theme.colorScheme.primary : null)),
            const SizedBox(height: 3),
            LinearPercentIndicator(percent: prog, lineHeight: 5, padding: EdgeInsets.zero,
              backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
              progressColor: m.isCurrentUser ? theme.colorScheme.primary : theme.colorScheme.secondary,
              barRadius: const Radius.circular(AppRadius.full)),
          ])),
          const SizedBox(width: 8),
          Text('${(prog * 100).round()}%', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: m.isCurrentUser ? theme.colorScheme.primary : null)),
        ]));
      }),
      const Divider(height: 1), const SizedBox(height: AppSpacing.sm),
      Row(children: [
        const Text('+', style: TextStyle(color: AppColors.gold, fontSize: 12)),
        Text('${room.pointsReward} pts on completion', style: const TextStyle(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.w600)),
        const Spacer(),
        TextButton.icon(icon: const Icon(Icons.exit_to_app_rounded, size: 14), label: const Text('Leave', style: TextStyle(fontSize: 12)),
          style: TextButton.styleFrom(foregroundColor: AppColors.error, padding: EdgeInsets.zero, minimumSize: const Size(0,0), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
          onPressed: () => showDialog(context: context, builder: (ctx) => AlertDialog(
            title: const Text('Leave Room?'), content: Text('Leave "${room.name}"?'),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              TextButton(onPressed: () { Navigator.pop(ctx); ref.read(socialRoomProvider.notifier).leaveRoom(room.id); },
                style: TextButton.styleFrom(foregroundColor: AppColors.error), child: const Text('Leave'))]))),
      ]),
    ])));
  }
}

class _Empty extends StatelessWidget {
  final VoidCallback onCreate;
  const _Empty({required this.onCreate});
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(AppSpacing.xl), child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Text('👥', style: TextStyle(fontSize: 64)), const SizedBox(height: AppSpacing.lg),
    Text('No active rooms', style: Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height: AppSpacing.sm),
    Text('Create a room to challenge friends, or enter a code to join one.',
      textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55))),
    const SizedBox(height: AppSpacing.xl),
    ElevatedButton.icon(icon: const Icon(Icons.add_rounded), label: const Text('Create a Room'), onPressed: onCreate),
  ])));
}

class _CreateSheet extends StatefulWidget {
  final void Function(String,String,RoomChallengeType,int,int) onCreate;
  const _CreateSheet({required this.onCreate});
  @override State<_CreateSheet> createState() => _CreateSheetState();
}

class _CreateSheetState extends State<_CreateSheet> {
  final _nc = TextEditingController(text: 'Focus Squad');
  String _emoji = '🏆'; RoomChallengeType _type = RoomChallengeType.totalMinutes;
  int _target = 120, _days = 7;
  final _emojis = ['🏆','🔥','⚡','🌿','🎯','💪','🚀','🌊'];
  final _types = [(RoomChallengeType.totalMinutes,'Total Focus Minutes',120),(RoomChallengeType.totalSessions,'Total Sessions',8),(RoomChallengeType.streak,'Daily Streak (days)',5),(RoomChallengeType.dailyMinutes,'Daily Min Each Day',30)];
  @override void dispose() { _nc.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg),
      child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text('Create a Room', style: theme.textTheme.titleLarge), const SizedBox(height: AppSpacing.lg),
        TextField(controller: _nc, decoration: const InputDecoration(labelText: 'Room name', border: OutlineInputBorder())),
        const SizedBox(height: AppSpacing.md),
        Text('Pick an emoji', style: theme.textTheme.titleSmall), const SizedBox(height: AppSpacing.sm),
        Wrap(spacing: AppSpacing.sm, children: _emojis.map((e) => GestureDetector(onTap: () => setState(() => _emoji = e),
          child: AnimatedContainer(duration: const Duration(milliseconds: 150), width: 44, height: 44,
            decoration: BoxDecoration(color: _emoji == e ? theme.colorScheme.primary.withOpacity(0.12) : theme.colorScheme.surface, borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: _emoji == e ? theme.colorScheme.primary : theme.colorScheme.outlineVariant.withOpacity(0.4), width: _emoji == e ? 2 : 1)),
            child: Center(child: Text(e, style: const TextStyle(fontSize: 22)))))).toList()),
        const SizedBox(height: AppSpacing.md),
        ..._types.map((t) { final (type, label, def) = t; return RadioListTile<RoomChallengeType>(title: Text(label, style: theme.textTheme.bodyMedium), value: type, groupValue: _type, contentPadding: EdgeInsets.zero, dense: true,
          onChanged: (v) { if (v != null) setState(() { _type = v; _target = def; }); }); }),
        const SizedBox(height: AppSpacing.sm),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Target: $_target', style: theme.textTheme.titleSmall),
            Slider(min: 10, max: 500, divisions: 49, value: _target.toDouble(), onChanged: (v) => setState(() => _target = v.round())),
          ])),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Duration: $_days days', style: theme.textTheme.titleSmall),
            Slider(min: 1, max: 30, divisions: 29, value: _days.toDouble(), onChanged: (v) => setState(() => _days = v.round())),
          ])),
        ]),
        const SizedBox(height: AppSpacing.md),
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: () => widget.onCreate(_nc.text.trim().isEmpty ? 'Focus Squad' : _nc.text.trim(), _emoji, _type, _target, _days),
          child: const Text('Create Room 🚀'))),
      ])));
  }
}
