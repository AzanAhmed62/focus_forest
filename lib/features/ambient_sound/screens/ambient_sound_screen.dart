
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/models/ambient_sound_model.dart';
import '../../../shared/providers/ambient_sound_provider.dart';
import '../../../shared/providers/subscription_provider.dart';

class AmbientSoundScreen extends ConsumerWidget {
  const AmbientSoundScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(ambientSoundProvider);
    final isPro = ref.watch(subscriptionProvider).isPro;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Ambient Sounds')),
      body: Column(children: [
        Container(
          margin: const EdgeInsets.all(AppSpacing.md),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.07),
            borderRadius: BorderRadius.circular(AppRadius.lg)),
          child: Row(children: [
            const Text('🎧', style: TextStyle(fontSize: 28)),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Focus Sounds', style: theme.textTheme.titleSmall),
              Text('Background audio plays automatically when you start a session.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6))),
            ])),
          ])),
        if (s.activeSoundId != 'none')
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(children: [
              const Icon(Icons.volume_down_rounded, size: 20),
              Expanded(child: Slider(
                value: s.volume,
                onChanged: (v) => ref.read(ambientSoundProvider.notifier).setVolume(v),
                activeColor: theme.colorScheme.primary)),
              const Icon(Icons.volume_up_rounded, size: 20),
            ])),
        Expanded(child: GridView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, mainAxisSpacing: AppSpacing.md, crossAxisSpacing: AppSpacing.md, childAspectRatio: 0.9),
          itemCount: AmbientSounds.all.length,
          itemBuilder: (ctx, i) {
            final sound = AmbientSounds.all[i];
            final isActive = s.activeSoundId == sound.id;
            final blocked = sound.isPro && !isPro;
            return _SoundTile(
              sound: sound, isActive: isActive, isBlocked: blocked,
              onTap: () async {
                if (blocked) {
                  _showProGate(context);
                  return;
                }
                await ref.read(ambientSoundProvider.notifier).selectSound(
                  sound.id, isPro: sound.isPro, userHasPro: isPro);
              });
          })),
      ]));
  }

  void _showProGate(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('✨', style: TextStyle(fontSize: 52)),
          const SizedBox(height: AppSpacing.md),
          Text('Focus Forest Pro', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          Text('Unlock Lo-Fi Beats, Thunderstorm, Fireplace and all premium sounds.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.65))),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () { Navigator.pop(context); context.push('/pro'); },
            child: const Text('View Pro Plans ✨'))),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Maybe later')),
          const SizedBox(height: AppSpacing.md),
        ])));
  }
}

class _SoundTile extends StatelessWidget {
  final AmbientSound sound;
  final bool isActive, isBlocked;
  final VoidCallback onTap;
  const _SoundTile({required this.sound, required this.isActive, required this.isBlocked, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isActive ? theme.colorScheme.primary.withOpacity(0.12) : theme.cardTheme.color,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: isActive ? theme.colorScheme.primary : theme.colorScheme.outlineVariant.withOpacity(0.4),
            width: isActive ? 2 : 1)),
        child: Stack(children: [
          Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(sound.emoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(height: 6),
            Text(sound.name, style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600, fontSize: 11,
              color: isBlocked ? theme.colorScheme.onSurface.withOpacity(0.35) : null),
              textAlign: TextAlign.center, maxLines: 2),
            if (isActive) ...[
              const SizedBox(height: 4),
              Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: theme.colorScheme.primary)),
            ],
          ])),
          if (isBlocked)
            Positioned(top: 6, right: 6, child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
              child: const Icon(Icons.lock_rounded, color: Colors.white, size: 10))),
        ])));
  }
}
