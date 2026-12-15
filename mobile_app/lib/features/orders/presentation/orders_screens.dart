import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/shared_widgets/nexora_skeleton.dart';
import '../../../core/shared_widgets/nexora_state_views.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../data/orders_repository.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  static const _stages = [
    'order_placed',
    'confirmed',
    'packed',
    'shipped',
    'out_for_delivery',
    'delivered',
  ];

  static const _labels = {
    'order_placed': 'Order Placed',
    'confirmed': 'Confirmed',
    'packed': 'Packed',
    'shipped': 'Shipped',
    'out_for_delivery': 'Out for Delivery',
    'delivered': 'Delivered',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders & Tracking')),
      body: ordersAsync.when(
        loading: () => const Padding(padding: EdgeInsets.all(16), child: NexoraSkeletonBox(height: 180)),
        error: (e, _) => NexoraErrorState(message: '$e'),
        data: (orders) {
          if (orders.isEmpty) {
            return const NexoraEmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No Orders Yet',
              subtitle: 'Your confirmed gaming hardware shipments will appear here.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (_, i) {
              final order = orders[i];
              final stageIndex = _stages.indexOf(order.orderStatus);
              final canCancel = ['order_placed', 'confirmed', 'packed'].contains(order.orderStatus);

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: NexoraColors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: NexoraColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(order.orderNumber, style: NexoraTypography.titleSmall()),
                        Text(
                          CurrencyFormatter.formatInr(order.totalAmount),
                          style: NexoraTypography.titleSmall(color: NexoraColors.primaryAccent),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Status: ${order.orderStatus.toUpperCase()} • Payment: ${order.paymentStatus.toUpperCase()}',
                      style: NexoraTypography.bodyMuted(),
                    ),
                    if (order.trackingNumber != null)
                      Text('Tracking: ${order.trackingNumber} (${order.courierName})', style: NexoraTypography.bodyMuted()),
                    const SizedBox(height: 12),

                    if (stageIndex >= 0)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(_stages.length, (idx) {
                            final reached = idx <= stageIndex;
                            return Row(
                              children: [
                                Chip(
                                  label: Text(_labels[_stages[idx]]!, style: const TextStyle(fontSize: 11)),
                                  backgroundColor: reached
                                      ? NexoraColors.primaryAccent.withValues(alpha: 0.2)
                                      : NexoraColors.secondaryBackground,
                                  side: BorderSide(color: reached ? NexoraColors.primaryAccent : NexoraColors.border),
                                ),
                                if (idx < _stages.length - 1) const Icon(Icons.chevron_right, size: 16),
                              ],
                            );
                          }),
                        ),
                      ),

                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (canCancel)
                          OutlinedButton(
                            onPressed: () async {
                              await ref.read(ordersRepositoryProvider).cancelOrder(order.id);
                              ref.invalidate(ordersListProvider);
                            },
                            child: const Text('Cancel Order'),
                          ),
                        if (order.orderStatus == 'delivered')
                          OutlinedButton(
                            onPressed: () async {
                              await ref.read(ordersRepositoryProvider).requestReturn(
                                    orderId: order.id,
                                    reason: 'Product issue / Replacement',
                                    description: 'Customer return requested from mobile app',
                                  );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Return request submitted!')),
                                );
                              }
                            },
                            child: const Text('Request Return'),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
