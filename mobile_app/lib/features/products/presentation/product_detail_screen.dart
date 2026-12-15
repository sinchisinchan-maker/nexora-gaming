import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/shared_widgets/nexora_button.dart';
import '../../../core/shared_widgets/nexora_product_card.dart';
import '../../../core/shared_widgets/nexora_skeleton.dart';
import '../../../core/shared_widgets/nexora_state_views.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../../cart/data/cart_provider.dart';
import '../../orders/data/orders_repository.dart';
import '../../wishlist/data/wishlist_comparison_providers.dart';
import '../data/product_repository.dart';
import '../domain/product_model.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  ProductVariant? _selectedVariant;
  int _activeImage = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(productRepositoryProvider).trackView(widget.productId));
  }

  void _openZoomGallery(List<String> images, int initialIndex) {
    showDialog(
      context: context,
      builder: (_) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            PageView.builder(
              controller: PageController(initialPage: initialIndex),
              itemCount: images.length,
              itemBuilder: (_, i) => InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(child: CachedNetworkImage(imageUrl: images[i])),
              ),
            ),
            Positioned(
              top: 40,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openReviewSheet(ProductModel product) {
    final orders = ref.read(ordersListProvider).valueOrNull ?? [];
    final eligibleMatches = orders.where((o) {
      return o.items.any((item) => item['product_id'] == product.id);
    });
    final eligibleOrder = eligibleMatches.isEmpty ? null : eligibleMatches.first;

    if (eligibleOrder == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only verified buyers of this item can submit a review.')),
      );
      return;
    }

    int rating = 5;
    final textCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: NexoraColors.cardBackground,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Write Verified Review (+75 XP)', style: NexoraTypography.headingMedium()),
              const SizedBox(height: 12),
              Row(
                children: List.generate(
                  5,
                  (i) => IconButton(
                    icon: Icon(
                      i < rating ? Icons.star_rounded : Icons.star_border_rounded,
                      color: NexoraColors.warning,
                      size: 30,
                    ),
                    onPressed: () => setModalState(() => rating = i + 1),
                  ),
                ),
              ),
              TextField(
                controller: textCtrl,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Share FPS performance, build quality...'),
              ),
              const SizedBox(height: 16),
              NexoraButton(
                label: 'SUBMIT REVIEW',
                onPressed: () async {
                  if (textCtrl.text.trim().isEmpty) return;
                  await ref.read(productRepositoryProvider).submitReview(
                        productId: product.id,
                        orderId: eligibleOrder.id,
                        rating: rating,
                        reviewText: textCtrl.text.trim(),
                      );
                  ref.invalidate(productReviewsProvider(product.id));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.productId));
    final reviewsAsync = ref.watch(productReviewsProvider(widget.productId));
    final allProducts = ref.watch(allProductsProvider).valueOrNull ?? [];
    final wishlist = ref.watch(wishlistProvider);

    return productAsync.when(
      loading: () => const Scaffold(body: SafeArea(child: Padding(padding: EdgeInsets.all(16), child: NexoraSkeletonBox(height: 360)))),
      error: (e, _) => Scaffold(appBar: AppBar(), body: NexoraErrorState(message: '$e')),
      data: (product) {
        if (product == null) {
          return Scaffold(appBar: AppBar(), body: const NexoraEmptyState(icon: Icons.error, title: 'Product Not Found', subtitle: 'This item may have been removed.'));
        }

        final selectedVariant = _selectedVariant ?? (product.variants.isNotEmpty ? product.variants.first : null);
        final effectivePrice = product.price + (selectedVariant?.additionalPrice ?? 0);
        final effectiveStock = selectedVariant?.stockQuantity ?? product.stockQuantity;
        final isWishlisted = wishlist.any((w) => w.id == product.id);
        final related = allProducts.where((p) => p.categoryId == product.categoryId && p.id != product.id).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(product.brandName),
            actions: [
              IconButton(
                icon: Icon(isWishlisted ? Icons.favorite : Icons.favorite_border, color: isWishlisted ? NexoraColors.error : null),
                onPressed: () => ref.read(wishlistProvider.notifier).toggle(product),
              ),
              IconButton(
                icon: const Icon(Icons.compare_arrows_rounded),
                onPressed: () {
                  final msg = ref.read(comparisonProvider.notifier).add(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(msg ?? 'Added to Comparison Arena')),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.share_rounded),
                onPressed: () => Share.share('Check out ${product.name} at ${CurrencyFormatter.formatInr(effectivePrice)} on NEXORA GAMING!'),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: NexoraColors.secondaryBackground,
                border: Border(top: BorderSide(color: NexoraColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(CurrencyFormatter.formatInr(effectivePrice), style: NexoraTypography.headingMedium(color: NexoraColors.primaryAccent)),
                        Text(
                          effectiveStock > 0 ? 'In Stock ($effectiveStock left)' : 'Out of Stock',
                          style: TextStyle(fontSize: 12, color: effectiveStock > 0 ? NexoraColors.success : NexoraColors.error),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: effectiveStock > 0
                        ? NexoraButton(
                            label: 'ADD TO CART',
                            onPressed: () async {
                              final err = await ref.read(cartProvider.notifier).addItem(product, variant: selectedVariant);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(err ?? 'Added to cart!')),
                                );
                              }
                            },
                          )
                        : OutlinedButton.icon(
                            onPressed: () async {
                              await ref.read(wishlistProvider.notifier).subscribeStockAlert(product.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Back-in-stock alert activated!')),
                                );
                              }
                            },
                            icon: const Icon(Icons.notifications_active_outlined),
                            label: const Text('Notify Me'),
                          ),
                  ),
                ],
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Gallery with Zoom
              if (product.images.isNotEmpty) ...[
                GestureDetector(
                  onTap: () => _openZoomGallery(product.images, _activeImage),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: SizedBox(
                      height: 260,
                      child: PageView.builder(
                        itemCount: product.images.length,
                        onPageChanged: (i) => setState(() => _activeImage = i),
                        itemBuilder: (_, i) => CachedNetworkImage(imageUrl: product.images[i], fit: BoxFit.cover),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text('Tap image to zoom (${_activeImage + 1}/${product.images.length})', style: NexoraTypography.bodyMuted()),
                ),
              ],
              const SizedBox(height: 16),

              Text(product.categoryName.toUpperCase(), style: const TextStyle(color: NexoraColors.secondaryAccent, fontWeight: FontWeight.w700, fontSize: 11, letterSpacing: 1)),
              const SizedBox(height: 6),
              Text(product.name, style: NexoraTypography.headingMedium()),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.star_rounded, color: NexoraColors.warning, size: 18),
                  const SizedBox(width: 4),
                  Text('${product.rating.toStringAsFixed(1)} Rating', style: NexoraTypography.bodyMedium()),
                  const SizedBox(width: 14),
                  Text('SKU: ${product.sku}', style: NexoraTypography.bodyMuted()),
                ],
              ),
              const SizedBox(height: 14),
              Text(product.description, style: NexoraTypography.bodyMedium(color: NexoraColors.secondaryText)),
              const SizedBox(height: 18),

              // Variants
              if (product.variants.isNotEmpty) ...[
                Text('Select Configuration', style: NexoraTypography.titleSmall()),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: product.variants.map((v) {
                    final isSelected = selectedVariant?.id == v.id;
                    return ChoiceChip(
                      label: Text('${v.variantValue}${v.additionalPrice > 0 ? ' (+₹${v.additionalPrice.toInt()})' : ''}'),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _selectedVariant = v),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
              ],

              // Warranty & Delivery
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: NexoraColors.cardBackground,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: NexoraColors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified_user_outlined, color: NexoraColors.primaryAccent, size: 20),
                        const SizedBox(width: 10),
                        Expanded(child: Text(product.warranty, style: NexoraTypography.bodyMedium())),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.local_shipping_outlined, color: NexoraColors.secondaryAccent, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            effectivePrice >= 2999 ? 'FREE Express Delivery across India (2-4 days)' : 'Standard Delivery ₹149 (Free above ₹2,999)',
                            style: NexoraTypography.bodyMedium(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Specifications
              if (product.specifications.isNotEmpty) ...[
                Text('Technical Specifications', style: NexoraTypography.titleSmall()),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: NexoraColors.cardBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: NexoraColors.border),
                  ),
                  child: Column(
                    children: product.specifications
                        .map((s) => ListTile(
                              dense: true,
                              title: Text(s.name, style: NexoraTypography.bodyMuted()),
                              trailing: Text(s.value, style: NexoraTypography.bodyMedium()),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Reviews
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Verified Gamer Reviews', style: NexoraTypography.titleSmall()),
                  TextButton(onPressed: () => _openReviewSheet(product), child: const Text('Write Review')),
                ],
              ),
              reviewsAsync.when(
                loading: () => const NexoraSkeletonBox(height: 70),
                error: (_, __) => const SizedBox.shrink(),
                data: (reviews) => reviews.isEmpty
                    ? Text('No reviews yet. Be the first verified buyer to review!', style: NexoraTypography.bodyMuted())
                    : Column(
                        children: reviews
                            .map((r) => Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: NexoraColors.cardBackground,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: NexoraColors.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(r.reviewerName, style: NexoraTypography.titleSmall().copyWith(fontSize: 13)),
                                          const Spacer(),
                                          Text('${r.rating} ★', style: const TextStyle(color: NexoraColors.warning, fontWeight: FontWeight.w700)),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(r.reviewText, style: NexoraTypography.bodyMuted()),
                                    ],
                                  ),
                                ))
                            .toList(),
                      ),
              ),

              if (related.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text('Related Gear', style: NexoraTypography.titleSmall()),
                const SizedBox(height: 10),
                SizedBox(
                  height: 265,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: related.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => SizedBox(
                      width: 170,
                      child: NexoraProductCard(
                        product: related[i],
                        onTap: () => context.push('/product/${related[i].id}'),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
