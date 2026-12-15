import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/shared_widgets/nexora_button.dart';
import '../../../core/shared_widgets/nexora_state_views.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../data/cart_provider.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _couponCtrl = TextEditingController();

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(title: Text('Your Loadout (${cart.itemCount})')),
      body: cart.items.isEmpty
          ? NexoraEmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Your Cart is Empty',
              subtitle: 'Add pro gaming peripherals, laptops, or custom setups to gear up.',
              actionLabel: 'Browse Hardware',
              onAction: () => context.go('/categories'),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final item = cart.items[i];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: NexoraColors.cardBackground,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: NexoraColors.border),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                width: 72,
                                height: 72,
                                child: item.product.primaryImage != null
                                    ? CachedNetworkImage(imageUrl: item.product.primaryImage!, fit: BoxFit.cover)
                                    : Container(color: NexoraColors.secondaryBackground),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: NexoraTypography.titleSmall().copyWith(fontSize: 14)),
                                  if (item.variant != null)
                                    Text('${item.variant!.variantName}: ${item.variant!.variantValue}', style: NexoraTypography.bodyMuted()),
                                  const SizedBox(height: 6),
                                  Text(CurrencyFormatter.formatInr(item.lineTotal), style: NexoraTypography.titleSmall(color: NexoraColors.primaryAccent)),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline, size: 20),
                                      onPressed: () => ref.read(cartProvider.notifier).updateQuantity(item, item.quantity - 1),
                                    ),
                                    Text('${item.quantity}', style: NexoraTypography.titleSmall()),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline, size: 20),
                                      onPressed: () => ref.read(cartProvider.notifier).updateQuantity(item, item.quantity + 1),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Coupon & Summary
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: NexoraColors.secondaryBackground,
                    border: Border(top: BorderSide(color: NexoraColors.border)),
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _couponCtrl,
                                decoration: const InputDecoration(
                                  hintText: 'Coupon code (e.g. NEXORA10)',
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              onPressed: () async {
                                final err = await ref.read(cartProvider.notifier).applyCoupon(_couponCtrl.text);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(err ?? 'Coupon applied!')),
                                  );
                                }
                              },
                              child: const Text('Apply'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _SummaryRow('Subtotal', CurrencyFormatter.formatInr(cart.subtotal)),
                        if (cart.discount > 0)
                          _SummaryRow('Discount (${cart.appliedCouponCode})', '-${CurrencyFormatter.formatInr(cart.discount)}', color: NexoraColors.success),
                        _SummaryRow('Delivery', cart.deliveryCharge == 0 ? 'FREE' : CurrencyFormatter.formatInr(cart.deliveryCharge)),
                        const Divider(height: 18),
                        _SummaryRow('Total', CurrencyFormatter.formatInr(cart.total), isBold: true),
                        const SizedBox(height: 14),
                        NexoraButton(
                          label: 'PROCEED TO CHECKOUT',
                          onPressed: () => context.push('/checkout'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final bool isBold;
  const _SummaryRow(this.label, this.value, {this.color, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: isBold ? NexoraTypography.titleSmall() : NexoraTypography.bodyMuted()),
          Text(
            value,
            style: (isBold ? NexoraTypography.headingMedium(color: NexoraColors.primaryAccent) : NexoraTypography.bodyMedium(color: color ?? NexoraColors.primaryText)),
          ),
        ],
      ),
    );
  }
}
