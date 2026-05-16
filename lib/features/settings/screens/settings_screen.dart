
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_themes.dart';
import '../../../shared/providers/user_provider.dart';
import '../../../shared/providers/shop_provider.dart';
import '../../../shared/providers/subscription_provider.dart';
import '../../../shared/providers/ambient_sound_provider.dart';
import '../../../shared/services/export_service.dart';
import '../../../shared/services/storage_service.dart';
import '../../../shared/services/notification_service.dart';
import '../../../shared/widgets/pro_badge.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notifsEnabled = true;
  @override void initState() { super.initState(); _notifsEnabled = ref.read(storageServiceProvider).notificationsEnabled; }

  Future<void> _toggleNotifs(bool v) async {
    await ref.read(storageServiceProvider).setNotificationsEnabled(v);
    if (!v) await ref.read(notificationServiceProvider).cancelAll();
    setState(() => _notifsEnabled = v);
  }

  Future<void> _showGoalPicker() async {
    final user = ref.read(userProvider).user; if (user == null) return;
    int sel = user.dailyGoalMinutes;
    final result = await showModalBottomSheet<int>(context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Daily Focus Goal', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.lg),
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm,
            children: [30,45,60,90,120,150,180].map((m) {
              final s = m == sel;
              return GestureDetector(onTap: () => setS(() => sel = m),
                child: AnimatedContainer(duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: s ? AppColors.primary : AppColors.primary.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(AppRadius.lg)),
                  child: Text('$m min', style: TextStyle(fontWeight: FontWeight.w600, color: s ? Colors.white : AppColors.primary))));
            }).toList()),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () => Navigator.pop(ctx, sel), child: const Text('Save Goal'))),
          const SizedBox(height: AppSpacing.md),
        ]))));
    if (result != null) {
      await ref.read(userProvider.notifier).updateDailyGoal(result);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Goal updated to $result min!')));
    }
  }

  Future<void> _confirmReset() async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Reset All Data?'),
      content: const Text('This will permanently delete ALL your progress, streaks, badges, and sessions. Cannot be undone.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.error), child: const Text('Reset Everything')),
      ]));
    if (ok == true && mounted) {
      await ref.read(sharedPreferencesProvider).clear();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All data cleared. Restart to start fresh.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user   = ref.watch(userProvider).user;
    final shop   = ref.watch(shopProvider);
    final isPro  = ref.watch(subscriptionProvider).isPro;
    final theme  = Theme.of(context);
    final activeT = AppThemes.byId(shop.activeThemeId);
    final sound  = ref.watch(ambientSoundProvider).activeSound;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(padding: const EdgeInsets.all(AppSpacing.md), children: [
        if (user != null) ...[
          _SHead('Profile'),
          Card(child: ListTile(
            leading: CircleAvatar(backgroundColor: AppColors.primary.withOpacity(0.1), radius: 24,
              child: Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primary))),
            title: Row(children: [Text(user.name, style: theme.textTheme.titleSmall), const SizedBox(width: 8), if (isPro) const ProBadge()]),
            subtitle: Text('Level ${user.level} · ${user.totalPoints} pts', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.55))))),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (!isPro) ...[
          _SHead('Upgrade'),
          Card(child: ListTile(leading: const Text('✨', style: TextStyle(fontSize: 28)), title: const Text('Go Pro', style: TextStyle(fontWeight: FontWeight.w700)), subtitle: const Text('Remove ads, unlock sounds, themes & analytics'), trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.gold), onTap: () => context.push('/pro'))),
          const SizedBox(height: AppSpacing.lg),
        ],
        _SHead('Focus Goals'),
        Card(child: _Tile(icon: Icons.timer_outlined, title: 'Daily Focus Goal',
          subtitle: user != null ? '${user.dailyGoalMinutes} minutes per day' : '60 min/day',
          onTap: _showGoalPicker, trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.primary))),
        const SizedBox(height: AppSpacing.lg),
        _SHead('Appearance'),
        Card(child: _Tile(icon: Icons.palette_outlined, title: 'Active Theme',
          subtitle: '${activeT.emoji} ${activeT.name}',
          onTap: () => context.go('/shop'), trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.primary))),
        const SizedBox(height: AppSpacing.lg),
        _SHead('Audio'),
        Card(child: _Tile(icon: Icons.music_note_outlined, title: 'Focus Sounds',
          subtitle: '${sound.emoji} ${sound.name}',
          onTap: () => context.push('/sounds'), trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.primary))),
        const SizedBox(height: AppSpacing.lg),
        _SHead('Notifications'),
        Card(child: _Tile(icon: Icons.notifications_outlined, title: 'Daily Reminders',
          subtitle: 'Get nudged to start your focus session',
          trailing: Switch(value: _notifsEnabled, onChanged: _toggleNotifs, activeColor: AppColors.primary))),
        const SizedBox(height: AppSpacing.lg),
        _SHead('Data Export'),
        Card(child: Column(children: [
          _Tile(icon: Icons.download_rounded, title: 'Export Sessions CSV', subtitle: 'Download all completed sessions',
            onTap: () => ref.read(exportServiceProvider).exportSessionsCSV()),
          const Divider(height: 1, indent: 56),
          _Tile(icon: Icons.download_outlined, title: 'Export Daily Stats CSV', subtitle: 'Download daily statistics',
            onTap: () => ref.read(exportServiceProvider).exportDailyStatsCSV()),
        ])),
        const SizedBox(height: AppSpacing.lg),
        _SHead('About'),
        Card(child: Column(children: [
          _Tile(icon: Icons.info_outline_rounded, title: 'App Version', subtitle: '1.2.0'),
          const Divider(height: 1, indent: 56),
          _Tile(icon: Icons.privacy_tip_outlined, title: 'Privacy Policy',
            subtitle: 'We only collect what we need',
            onTap: () => showDialog(context: context, builder: (_) => AlertDialog(
              title: const Text('Privacy Policy'),
              content: const Text('Focus Forest stores all data locally on your device. We collect only session stats, challenge progress, and your chosen username. No data is sold or shared. AdMob serves ads; opt out in device settings.'),
              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Got it'))]))),
        ])),
        const SizedBox(height: AppSpacing.lg),
        _SHead('Danger Zone'),
        Card(child: _Tile(icon: Icons.delete_outline_rounded, title: 'Reset All Data',
          subtitle: 'Permanently delete all progress', iconColor: AppColors.error, titleColor: AppColors.error, onTap: _confirmReset)),
        const SizedBox(height: AppSpacing.xxl),
        Center(child: Text('Made with 🌿 by Focus Forest', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.35)))),
        const SizedBox(height: AppSpacing.lg),
      ]));
  }
}

class _SHead extends StatelessWidget {
  final String text;
  const _SHead(this.text);
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(left: 4, bottom: AppSpacing.sm, top: 2),
    child: Text(text.toUpperCase(), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2,
      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.45))));
}

class _Tile extends StatelessWidget {
  final IconData icon; final String title, subtitle;
  final VoidCallback? onTap; final Widget? trailing;
  final Color? iconColor, titleColor;
  const _Tile({required this.icon, required this.title, required this.subtitle,
    this.onTap, this.trailing, this.iconColor, this.titleColor});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(onTap: onTap,
      leading: Container(width: 36, height: 36,
        decoration: BoxDecoration(color: (iconColor ?? AppColors.primary).withOpacity(0.1), borderRadius: BorderRadius.circular(AppRadius.sm)),
        child: Icon(icon, color: iconColor ?? AppColors.primary, size: 20)),
      title: Text(title, style: theme.textTheme.titleSmall?.copyWith(color: titleColor)),
      subtitle: Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.55))),
      trailing: trailing,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4));
  }
}
