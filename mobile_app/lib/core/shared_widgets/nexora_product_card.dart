import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../theme/nexora_colors.dart';
import '../theme/nexora_typography.dart';
import '../utilities/currency_formatter.dart';
import '../../features/products/domain/product_model.dart';

class NexoraProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;
  final VoidCallback? onAddToCart;
  final VoidCallback? onToggleWishlist;
  final VoidCallback? onCompare;
  final bool isWishlisted;

  const NexoraProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onAddToCart,
    this.onToggleWishlist,
    this.onCompare,
    this.isWishlisted = false,
  });

  @override
  Widget build(BuildContext context) {
    final discount = CurrencyFormatter.discountPercent(product.price, product.originalPrice);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: NexoraColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: NexoraColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                  child: AspectRatio(
                    aspectRatio: 1.25,
                    child: product.primaryImage != null
                        ? CachedNetworkImage(
                            imageUrl: product.primaryImage!,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(color: NexoraColors.secondaryBackground),
                            errorWidget: (_, __, ___) => const Icon(Icons.videogame_asset, size: 36),
                          )
                        : Container(
                            color: NexoraColors.secondaryBackground,
                            child: const Icon(Icons.videogame_asset, size: 36),
                          ),
                  ),
                ),
                if (discount > 0)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: NexoraColors.primaryAccent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '-$discount%',
                        style: const TextStyle(
                          color: NexoraColors.primaryBackground,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                if (onToggleWishlist != null)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: NexoraColors.primaryBackground.withValues(alpha: 0.72),
                      shape: const CircleBorder(),
                      child: IconButton(
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        padding: EdgeInsets.zero,
                        iconSize: 18,
                        onPressed: onToggleWishlist,
                        icon: Icon(
                          isWishlisted ? Icons.favorite : Icons.favorite_border,
                          color: isWishlisted ? NexoraColors.error : NexoraColors.primaryText,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.brandName.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                        color: NexoraColors.secondaryAccent,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: NexoraTypography.titleSmall().copyWith(fontSize: 13.5),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 14, color: NexoraColors.warning),
                        const SizedBox(width: 3),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 12, color: NexoraColors.secondaryText),
                        ),
                        const Spacer(),
                        if (onCompare != null)
                          InkWell(
                            onTap: onCompare,
                            child: const Padding(
                              padding: EdgeInsets.all(2),
                              child: Icon(Icons.compare_arrows, size: 17, color: NexoraColors.secondaryText),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                CurrencyFormatter.formatInr(product.price),
                                style: NexoraTypography.titleSmall(color: NexoraColors.primaryAccent)
                                    .copyWith(fontSize: 15),
                              ),
                              if (product.originalPrice != null && product.originalPrice! > product.price)
                                Text(
                                  CurrencyFormatter.formatInr(product.originalPrice!),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: NexoraColors.secondaryText,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (onAddToCart != null)
                          InkWell(
                            onTap: product.stockQuantity > 0 ? onAddToCart : null,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: product.stockQuantity > 0
                                    ? NexoraColors.primaryAccent
                                    : NexoraColors.border,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.add_shopping_cart_rounded,
                                size: 16,
                                color: NexoraColors.primaryBackground,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
