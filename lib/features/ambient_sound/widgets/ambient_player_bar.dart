
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/providers/ambient_sound_provider.dart';

class AmbientPlayerBar extends ConsumerWidget {
  const AmbientPlayerBar({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(ambientSoundProvider);
    final theme = Theme.of(context);
    if (s.activeSoundId == 'none') return const SizedBox.shrink();
    final sound = s.activeSound;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.07),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.15))),
      child: Row(children: [
        Text(sound.emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(sound.name,
          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600))),
        SizedBox(width: 100, child: Slider(
          value: s.volume, min: 0, max: 1,
          onChanged: (v) => ref.read(ambientSoundProvider.notifier).setVolume(v),
          activeColor: theme.colorScheme.primary)),
        Icon(s.isPlaying ? Icons.volume_up_rounded : Icons.volume_off_rounded,
          color: theme.colorScheme.primary.withOpacity(0.6), size: 18),
      ]));
  }
}
