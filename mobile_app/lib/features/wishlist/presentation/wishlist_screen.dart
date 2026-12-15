import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/shared_widgets/nexora_product_card.dart';
import '../../../core/shared_widgets/nexora_state_views.dart';
import '../../cart/data/cart_provider.dart';
import '../data/wishlist_comparison_providers.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistProvider);

    return Scaffold(
      appBar: AppBar(title: Text('Wishlist (${wishlist.length})')),
      body: wishlist.isEmpty
          ? NexoraEmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Your Wishlist is Empty',
              subtitle: 'Save gear you want to track for price drops and back-in-stock alerts.',
              actionLabel: 'Explore Gear',
              onAction: () => context.go('/home'),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: wishlist.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.65,
              ),
              itemBuilder: (_, i) {
                final product = wishlist[i];
                return NexoraProductCard(
                  product: product,
                  isWishlisted: true,
                  onTap: () => context.push('/product/${product.id}'),
                  onToggleWishlist: () => ref.read(wishlistProvider.notifier).toggle(product),
                  onAddToCart: () async {
                    final err = await ref.read(cartProvider.notifier).addItem(product);
                    if (err == null) {
                      await ref.read(wishlistProvider.notifier).toggle(product);
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(err ?? 'Moved ${product.name} to cart')),
                      );
                    }
                  },
                );
              },
            ),
    );
  }
}
