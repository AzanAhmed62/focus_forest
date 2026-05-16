
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/avatar_constants.dart';
import '../../../core/theme/app_themes.dart';
import '../../../shared/providers/shop_provider.dart';
import '../../../shared/providers/user_provider.dart';

class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});
  @override ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  @override void initState() { super.initState(); _tabs = TabController(length: 2, vsync: this); }
  @override void dispose() { _tabs.dispose(); super.dispose(); }

  void _snack(String msg, bool ok) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg), backgroundColor: ok ? AppColors.success : AppColors.warning,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md))));

  Future<void> _buyTheme(AppThemeConfig t) async {
    final r = await ref.read(shopProvider.notifier).purchaseTheme(t);
    if (!mounted) return;
    switch (r) {
      case PurchaseResult.success:   _snack('${t.emoji} ${t.name} unlocked & equipped!', true);
      case PurchaseResult.equipped:  _snack('${t.emoji} ${t.name} equipped!', true);
      case PurchaseResult.insufficientFunds: _snack('Not enough points!', false);
      case PurchaseResult.error:     _snack('Something went wrong.', false);
    }
  }

  Future<void> _buyAvatar(Map<String, dynamic> av) async {
    final r = await ref.read(shopProvider.notifier).purchaseAvatar(av);
    if (!mounted) return;
    switch (r) {
      case PurchaseResult.success: case PurchaseResult.equipped:
        _snack('${av['emoji']} ${av['name']} equipped!', true);
      case PurchaseResult.insufficientFunds: _snack('Not enough points!', false);
      case PurchaseResult.error: _snack('Something went wrong.', false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user  = ref.watch(userProvider).user;
    final shop  = ref.watch(shopProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Focus Shop'),
        bottom: TabBar(controller: _tabs,
          labelColor: theme.colorScheme.primary, unselectedLabelColor: theme.colorScheme.onSurface.withOpacity(0.5),
          indicatorColor: theme.colorScheme.primary,
          tabs: const [Tab(icon: Icon(Icons.palette_outlined), text: 'Themes'), Tab(icon: Icon(Icons.face_outlined), text: 'Avatars')])),
      body: Column(children: [
        if (user != null)
          Container(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            color: theme.colorScheme.surface,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('⭐', style: TextStyle(fontSize: 20)), const SizedBox(width: AppSpacing.sm),
              Text('${user.totalPoints} points available', style: theme.textTheme.titleSmall?.copyWith(color: AppColors.gold)),
            ])),
        Expanded(child: TabBarView(controller: _tabs, children: [
          // Themes tab
          GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: AppSpacing.md, crossAxisSpacing: AppSpacing.md, childAspectRatio: 0.82),
            itemCount: AppThemes.all.length,
            itemBuilder: (ctx, i) {
              final t = AppThemes.all[i];
              final owned  = t.cost == 0 || shop.hasPurchased(t.id);
              final active = shop.activeThemeId == t.id;
              final afford = (user?.totalPoints ?? 0) >= t.cost;
              return GestureDetector(onTap: () => _buyTheme(t), child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: theme.cardTheme.color, borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(color: active ? t.primaryColor : theme.colorScheme.outlineVariant.withOpacity(0.4), width: active ? 2.5 : 1),
                  boxShadow: active ? [BoxShadow(color: t.primaryColor.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 4))] : null),
                child: Column(children: [
                  Container(height: 90, decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [t.primaryColor, t.secondaryColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl - 1))),
                    child: Stack(children: [
                      Center(child: Text(t.emoji, style: const TextStyle(fontSize: 36))),
                      if (active) Positioned(top: 8, right: 8, child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(AppRadius.full)),
                        child: Text('Active', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: t.primaryColor)))),
                    ])),
                  Padding(padding: const EdgeInsets.all(AppSpacing.sm), child: Column(children: [
                    Text(t.name, style: theme.textTheme.titleSmall, textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    owned
                      ? Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(AppRadius.full)),
                          child: const Text('Owned ✓', style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w600)))
                      : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          const Text('⭐', style: TextStyle(fontSize: 13)), const SizedBox(width: 3),
                          Text('${t.cost}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                            color: afford ? AppColors.gold : theme.colorScheme.onSurface.withOpacity(0.35))),
                        ]),
                  ])),
                ])));
            }),
          // Avatars tab
          GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: AppSpacing.md, crossAxisSpacing: AppSpacing.md, childAspectRatio: 0.85),
            itemCount: AvatarDefinitions.all.length,
            itemBuilder: (ctx, i) {
              final av     = AvatarDefinitions.all[i];
              final id     = av['id'] as String;
              final cost   = av['cost'] as int;
              final owned  = cost == 0 || shop.hasPurchased(id);
              final active = shop.activeAvatarId == id;
              final afford = (user?.totalPoints ?? 0) >= cost;
              return GestureDetector(onTap: () => _buyAvatar(av), child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: theme.cardTheme.color, borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(color: active ? theme.colorScheme.primary : theme.colorScheme.outlineVariant.withOpacity(0.4), width: active ? 2.5 : 1)),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(av['emoji'] as String, style: const TextStyle(fontSize: 40)),
                  const SizedBox(height: 6),
                  Text(av['name'] as String, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 11), textAlign: TextAlign.center, maxLines: 2),
                  const SizedBox(height: 4),
                  owned
                    ? Text(active ? '✓ Equipped' : 'Owned', style: TextStyle(fontSize: 10, color: active ? theme.colorScheme.primary : AppColors.success, fontWeight: FontWeight.w600))
                    : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Text('⭐', style: TextStyle(fontSize: 11)), const SizedBox(width: 2),
                        Text('$cost', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: afford ? AppColors.gold : theme.colorScheme.onSurface.withOpacity(0.3))),
                      ]),
                ])));
            }),
        ])),
      ]));
  }
}
