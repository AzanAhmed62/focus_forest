
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/models/challenge_model.dart';
import '../../../shared/providers/custom_challenge_provider.dart';

class CustomChallengeScreen extends ConsumerWidget {
  const CustomChallengeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challenges = ref.watch(customChallengeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My Challenges')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBuilder(context, ref),
        icon: const Icon(Icons.add_rounded), label: const Text('New Challenge')),
      body: challenges.isEmpty
        ? Center(child: Padding(padding: const EdgeInsets.all(AppSpacing.xl), child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🎯', style: TextStyle(fontSize: 64)), const SizedBox(height: AppSpacing.lg),
            Text('No custom challenges', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text('Build your own challenges tailored to your goals.', textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55))),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton.icon(icon: const Icon(Icons.add_rounded), label: const Text('Create Challenge'),
              onPressed: () => _showBuilder(context, ref)),
          ])))
        : ListView.builder(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xxl),
            itemCount: challenges.length,
            itemBuilder: (_, i) => _ChallengeCard(
              challenge: challenges[i],
              onDelete: () => ref.read(customChallengeProvider.notifier).deleteChallenge(challenges[i].id))));
  }

  void _showBuilder(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
      builder: (_) => _BuilderSheet(onCreate: (title, desc, icon, mins, sessions, pts) async {
        Navigator.pop(context);
        final c = await ref.read(customChallengeProvider.notifier).createCustomChallenge(
          title: title, description: desc, icon: icon, targetMinutes: mins, targetSessions: sessions, pointsReward: pts);
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${c.icon} "${c.title}" created!'), backgroundColor: AppColors.success));
      }));
  }
}

class _ChallengeCard extends StatelessWidget {
  final ChallengeModel challenge; final VoidCallback onDelete;
  const _ChallengeCard({required this.challenge, required this.onDelete});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); final done = challenge.isCompleted;
    final color = done ? AppColors.success : theme.colorScheme.primary;
    return Card(margin: const EdgeInsets.only(bottom: AppSpacing.sm), child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(challenge.icon, style: const TextStyle(fontSize: 28)), const SizedBox(width: AppSpacing.sm),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(challenge.title, style: theme.textTheme.titleSmall?.copyWith(decoration: done ? TextDecoration.lineThrough : null)),
          Text(challenge.description, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.55)), maxLines: 2, overflow: TextOverflow.ellipsis),
        ])),
        Column(children: [Text('+${challenge.pointsReward}', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)), const Text('pts', style: TextStyle(color: AppColors.gold, fontSize: 10))]),
        const SizedBox(width: AppSpacing.sm),
        IconButton(icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error), onPressed: onDelete, padding: EdgeInsets.zero, constraints: const BoxConstraints()),
      ]),
      const SizedBox(height: AppSpacing.sm),
      LinearPercentIndicator(percent: challenge.progress, lineHeight: 7, padding: EdgeInsets.zero,
        backgroundColor: color.withOpacity(0.1), progressColor: color, barRadius: const Radius.circular(AppRadius.full),
        trailing: Padding(padding: const EdgeInsets.only(left: 8), child: Text(challenge.progressLabel, style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.5))))),
      if (done) const Padding(padding: EdgeInsets.only(top: 4), child: Text('✓ Completed!', style: TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w600))),
    ])));
  }
}

class _BuilderSheet extends StatefulWidget {
  final void Function(String,String,String,int,int,int) onCreate;
  const _BuilderSheet({required this.onCreate});
  @override State<_BuilderSheet> createState() => _BuilderSheetState();
}

class _BuilderSheetState extends State<_BuilderSheet> {
  final _tc = TextEditingController(); final _dc = TextEditingController();
  String _icon = '🎯'; bool _useTime = true;
  int _targetMins = 60, _targetSess = 4;
  int get _pts => (_useTime ? _targetMins * 2 : _targetSess * 30).clamp(50, 1000);
  final _icons = ['🎯','🔥','⚡','🌿','💪','🚀','🏆','📚','🎮','🎨','🧘','🏃'];
  @override void dispose() { _tc.dispose(); _dc.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg),
      child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text('Build a Challenge', style: theme.textTheme.titleLarge), const SizedBox(height: AppSpacing.lg),
        TextField(controller: _tc, decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder())),
        const SizedBox(height: AppSpacing.sm),
        TextField(controller: _dc, decoration: const InputDecoration(labelText: 'Description (optional)', border: OutlineInputBorder()), maxLines: 2),
        const SizedBox(height: AppSpacing.md),
        Text('Icon', style: theme.textTheme.titleSmall), const SizedBox(height: AppSpacing.sm),
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: _icons.map((e) => GestureDetector(onTap: () => setState(() => _icon = e),
          child: AnimatedContainer(duration: const Duration(milliseconds: 130), width: 42, height: 42,
            decoration: BoxDecoration(color: _icon == e ? theme.colorScheme.primary.withOpacity(0.12) : theme.colorScheme.surface, borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: _icon == e ? theme.colorScheme.primary : theme.colorScheme.outlineVariant.withOpacity(0.4), width: _icon == e ? 2 : 1)),
            child: Center(child: Text(e, style: const TextStyle(fontSize: 20)))))).toList()),
        const SizedBox(height: AppSpacing.md),
        Row(children: [
          Expanded(child: GestureDetector(onTap: () => setState(() => _useTime = true), child: AnimatedContainer(duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: _useTime ? theme.colorScheme.primary : theme.colorScheme.primary.withOpacity(0.07), borderRadius: const BorderRadius.horizontal(left: Radius.circular(AppRadius.lg))),
            child: Text('⏱ By Time', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600, color: _useTime ? Colors.white : theme.colorScheme.primary))))),
          Expanded(child: GestureDetector(onTap: () => setState(() => _useTime = false), child: AnimatedContainer(duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: !_useTime ? theme.colorScheme.primary : theme.colorScheme.primary.withOpacity(0.07), borderRadius: const BorderRadius.horizontal(right: Radius.circular(AppRadius.lg))),
            child: Text('🍅 By Sessions', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600, color: !_useTime ? Colors.white : theme.colorScheme.primary))))),
        ]),
        const SizedBox(height: AppSpacing.md),
        if (_useTime) ...[
          Text('Target: $_targetMins minutes', style: theme.textTheme.titleSmall),
          Slider(value: _targetMins.toDouble(), min: 10, max: 300, divisions: 29, onChanged: (v) => setState(() => _targetMins = v.round())),
        ] else ...[
          Text('Target: $_targetSess sessions', style: theme.textTheme.titleSmall),
          Slider(value: _targetSess.toDouble(), min: 1, max: 20, divisions: 19, onChanged: (v) => setState(() => _targetSess = v.round())),
        ],
        Container(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: BoxDecoration(color: AppColors.gold.withOpacity(0.1), borderRadius: BorderRadius.circular(AppRadius.md)),
          child: Row(children: [const Text('⭐', style: TextStyle(fontSize: 16)), const SizedBox(width: AppSpacing.sm),
            Text('Completion reward: $_pts points', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w600))])),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: () {
            if (_tc.text.trim().isEmpty) return;
            widget.onCreate(_tc.text.trim(), _dc.text.trim().isEmpty ? (_useTime ? 'Focus for $_targetMins minutes' : 'Complete $_targetSess sessions') : _dc.text.trim(), _icon,
              _useTime ? _targetMins : 0, _useTime ? 1 : _targetSess, _pts);
          },
          child: const Text('Create Challenge 🎯'))),
      ])));
  }
}
