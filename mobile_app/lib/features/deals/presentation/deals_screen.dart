import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/shared_widgets/nexora_product_card.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../../cart/data/cart_provider.dart';
import '../../gaming_setup/data/gaming_ecosystem_repository.dart';
import '../../products/data/product_repository.dart';

class DealsScreen extends ConsumerStatefulWidget {
  const DealsScreen({super.key});

  @override
  ConsumerState<DealsScreen> createState() => _DealsScreenState();
}

class _DealsScreenState extends ConsumerState<DealsScreen> {
  late Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatCountdown(String iso) {
    final end = DateTime.tryParse(iso)?.toLocal();
    if (end == null || end.isBefore(_now)) return 'Ended';
    final diff = end.difference(_now);
    return '${diff.inHours}h ${(diff.inMinutes % 60).toString().padLeft(2, '0')}m ${(diff.inSeconds % 60).toString().padLeft(2, '0')}s';
  }

  @override
  Widget build(BuildContext context) {
    final flashAsync = ref.watch(flashSalesProvider);
    final bundlesAsync = ref.watch(bundlesProvider);
    final productsAsync = ref.watch(allProductsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Deal Radar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Active Flash Sales', style: NexoraTypography.headingMedium()),
          const SizedBox(height: 10),
          flashAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('$e'),
            data: (sales) => sales.isEmpty
                ? Text('No live flash sales right now.', style: NexoraTypography.bodyMuted())
                : Column(
                    children: sales
                        .map((s) => Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: NexoraColors.cardBackground,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: NexoraColors.primaryAccent.withValues(alpha: 0.5)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.flash_on_rounded, color: NexoraColors.primaryAccent, size: 28),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(s['title'] as String, style: NexoraTypography.titleSmall()),
                                        Text('Ends in ${_formatCountdown(s['end_time'].toString())}', style: const TextStyle(color: NexoraColors.warning, fontWeight: FontWeight.w700)),
                                      ],
                                    ),
                                  ),
                                  Chip(label: Text('${s['discount_percentage']}% OFF')),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
          ),
          const SizedBox(height: 20),
          Text('Bundle Offers', style: NexoraTypography.headingMedium()),
          const SizedBox(height: 10),
          bundlesAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (bundles) => Column(
              children: bundles
                  .map((b) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: NexoraColors.cardBackground,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: NexoraColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text(b['title'] as String, style: NexoraTypography.titleSmall())),
                                Text('Save ${CurrencyFormatter.formatInr(num.parse(b['discount'].toString()))}', style: const TextStyle(color: NexoraColors.primaryAccent, fontWeight: FontWeight.w700)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(b['description'] as String? ?? '', style: NexoraTypography.bodyMuted()),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 20),
          Text('Trending Discounts', style: NexoraTypography.headingMedium()),
          const SizedBox(height: 10),
          productsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (products) {
              final deals = products.where((p) => p.originalPrice != null && p.originalPrice! > p.price).toList();
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: deals.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.65,
                ),
                itemBuilder: (_, i) => NexoraProductCard(
                  product: deals[i],
                  onTap: () => context.push('/product/${deals[i].id}'),
                  onAddToCart: () => ref.read(cartProvider.notifier).addItem(deals[i]),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
