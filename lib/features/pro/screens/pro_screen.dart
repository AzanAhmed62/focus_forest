
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/providers/subscription_provider.dart';

class ProScreen extends ConsumerWidget {
  const ProScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = ref.watch(subscriptionProvider);
    final theme = Theme.of(context);
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(expandedHeight: 260, pinned: true, flexibleSpace: FlexibleSpaceBar(
          background: Container(
            decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF1A237E), Color(0xFF4A148C)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
            child: SafeArea(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const SizedBox(height: 48),
              const Text('✨', style: TextStyle(fontSize: 64)),
              const SizedBox(height: AppSpacing.md),
              const Text('Focus Forest Pro', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
              Text('Unlock your full potential', style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 15)),
            ]))))),
        SliverPadding(padding: const EdgeInsets.all(AppSpacing.lg), sliver: SliverList(delegate: SliverChildListDelegate([
          if (sub.isPro) ...[
            Container(padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFB300), Color(0xFFFF8F00)]), borderRadius: BorderRadius.circular(AppRadius.xl)),
              child: Row(children: [
                const Text('✨', style: TextStyle(fontSize: 32)), const SizedBox(width: AppSpacing.md),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text("You're a Pro member!", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                  Text('All features unlocked. Thank you for supporting Focus Forest!', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13)),
                ])),
              ])),
            const SizedBox(height: AppSpacing.xl),
          ],
          Text('What you get', style: theme.textTheme.titleMedium), const SizedBox(height: AppSpacing.md),
          ...[
            ('🔇','Remove All Ads','Completely ad-free experience'),
            ('🎵','Premium Sounds','Lo-Fi Beats, Thunderstorm, Fireplace + future packs'),
            ('🎨','All Themes','Every colour palette, including future exclusives'),
            ('📊','Advanced Analytics','Hourly heatmap, 30-day trends, session deep-dives'),
            ('🏆','Pro Badge','Exclusive Pro crown on your leaderboard profile'),
            ('⚡','Unlimited Chains','Chain up to 12 Pomodoros (vs 8 on free)'),
          ].map((f) => Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: Row(children: [
            Container(width: 44, height: 44, decoration: BoxDecoration(color: const Color(0xFF4A148C).withOpacity(0.08), borderRadius: BorderRadius.circular(AppRadius.md)),
              child: Center(child: Text(f.$1, style: const TextStyle(fontSize: 22)))),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(f.$2, style: theme.textTheme.titleSmall),
              Text(f.$3, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.55))),
            ])),
            const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
          ]))),
          const SizedBox(height: AppSpacing.md),
          if (!sub.isPro) ...[
            Text('Choose a plan', style: theme.textTheme.titleMedium), const SizedBox(height: AppSpacing.md),
            if (sub.isLoading) const Center(child: CircularProgressIndicator())
            else if (sub.availableProducts.isEmpty)
              _MockPlans(onPurchase: (id) async {
                await ref.read(subscriptionProvider.notifier).devUnlockPro();
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✨ Pro unlocked!')));
              })
            else ..._buildProductCards(context, ref, sub.availableProducts),
            if (sub.errorMessage != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(sub.errorMessage!, style: TextStyle(color: theme.colorScheme.error), textAlign: TextAlign.center),
            ],
            const SizedBox(height: AppSpacing.md),
            Center(child: TextButton(onPressed: () => ref.read(subscriptionProvider.notifier).restorePurchases(), child: const Text('Restore purchases'))),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text('Subscriptions renew automatically. Cancel anytime in Google Play.',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.4)), textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xxl),
        ]))),
      ]));
  }

  List<Widget> _buildProductCards(BuildContext context, WidgetRef ref, List<ProductDetails> products) {
    return products.map((p) {
      final isYearly = p.id == kProYearlyId; final isLifetime = p.id == kProLifetimeId;
      return _PlanCard(
        title: isLifetime ? 'Lifetime' : isYearly ? 'Yearly' : 'Monthly',
        price: p.price, badge: isYearly ? 'Best Value' : null,
        subtitle: isLifetime ? 'Pay once, own forever' : isYearly ? 'Billed annually — save 40%' : 'Billed monthly',
        onTap: () => ref.read(subscriptionProvider.notifier).purchase(p));
    }).toList();
  }
}

class _MockPlans extends StatelessWidget {
  final ValueChanged<String> onPurchase;
  const _MockPlans({required this.onPurchase});
  @override
  Widget build(BuildContext context) => Column(children: [
    _PlanCard(title: 'Monthly', price: r'$2.99 / mo', subtitle: 'Billed monthly — cancel anytime', onTap: () => onPurchase(kProMonthlyId)),
    _PlanCard(title: 'Yearly', price: r'$19.99 / yr', badge: 'Best Value', subtitle: 'Billed annually — save 44%', onTap: () => onPurchase(kProYearlyId)),
    _PlanCard(title: 'Lifetime', price: r'$39.99', subtitle: 'Pay once, own forever', onTap: () => onPurchase(kProLifetimeId)),
  ]);
}

class _PlanCard extends StatelessWidget {
  final String title, price, subtitle; final String? badge; final VoidCallback onTap;
  const _PlanCard({required this.title, required this.price, required this.subtitle, this.badge, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); final featured = badge != null;
    return GestureDetector(onTap: onTap, child: Container(margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: featured ? const Color(0xFF4A148C).withOpacity(0.07) : theme.cardTheme.color,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: featured ? const Color(0xFF4A148C) : theme.colorScheme.outlineVariant.withOpacity(0.4), width: featured ? 2 : 1)),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(title, style: theme.textTheme.titleSmall),
            if (badge != null) ...[const SizedBox(width: 8), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(AppRadius.full)),
              child: Text(badge!, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)))],
          ]),
          Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.55))),
        ])),
        Text(price, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: featured ? const Color(0xFF4A148C) : theme.colorScheme.onSurface)),
      ])));
  }
}
