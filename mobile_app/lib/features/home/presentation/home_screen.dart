import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/shared_widgets/nexora_product_card.dart';
import '../../../core/shared_widgets/nexora_skeleton.dart';
import '../../../core/shared_widgets/nexora_state_views.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';
import '../../cart/data/cart_provider.dart';
import '../../gaming_setup/data/gaming_ecosystem_repository.dart';
import '../../products/data/product_repository.dart';
import '../../products/domain/product_model.dart';
import '../../wishlist/data/wishlist_comparison_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final productsAsync = ref.watch(allProductsProvider);
    final setupsAsync = ref.watch(communitySetupsProvider);
    final wishlist = ref.watch(wishlistProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: NexoraColors.primaryAccent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.bolt_rounded, size: 18, color: NexoraColors.primaryBackground),
            ),
            const SizedBox(width: 10),
            Text(AppConstants.brandName, style: NexoraTypography.titleSmall()),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            tooltip: 'Scan Barcode / QR',
            onPressed: () => context.push('/scanner'),
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border_rounded),
            onPressed: () => context.push('/wishlist'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(categoriesProvider);
          ref.invalidate(allProductsProvider);
          ref.invalidate(communitySetupsProvider);
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth >= 680;
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Search Bar
                        InkWell(
                          onTap: () => context.push('/search'),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(
                              color: NexoraColors.secondaryBackground,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: NexoraColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.search_rounded, color: NexoraColors.primaryAccent),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Try "Gaming mouse under ₹2000"',
                                    style: NexoraTypography.bodyMuted(),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const Icon(Icons.tune_rounded, size: 18, color: NexoraColors.secondaryText),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Hero Banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF141A24), Color(0xFF1D1332)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: NexoraColors.secondaryAccent.withValues(alpha: 0.45)),
                            boxShadow: NexoraColors.subtleNeonGlow(color: NexoraColors.secondaryAccent),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: NexoraColors.primaryAccent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'SEASON DROP • UP TO 25% OFF',
                                  style: TextStyle(
                                    color: NexoraColors.primaryBackground,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text('LEVEL UP YOUR GAME.', style: NexoraTypography.displayLarge()),
                              const SizedBox(height: 6),
                              Text(
                                'Esports-grade laptops, 360Hz OLED displays & custom RTX rigs.',
                                style: NexoraTypography.bodyMuted(),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () => context.push('/deals'),
                                    icon: const Icon(Icons.flash_on_rounded, size: 18),
                                    label: const Text('Deal Radar'),
                                    style: ElevatedButton.styleFrom(minimumSize: const Size(140, 44)),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => context.push('/ai-recommender'),
                                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                                    label: const Text('AI Gear Advisor'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05),
                        const SizedBox(height: 20),

                        // Quick Modules Bar
                        SizedBox(
                          height: 44,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _QuickChip(icon: Icons.auto_awesome, label: 'AI Recommender', onTap: () => context.push('/ai-recommender')),
                              _QuickChip(icon: Icons.build_circle_outlined, label: 'Setup Builder', onTap: () => context.go('/setup-builder')),
                              _QuickChip(icon: Icons.flash_on, label: 'Deal Radar', onTap: () => context.push('/deals')),
                              _QuickChip(icon: Icons.military_tech, label: 'XP & Rewards', onTap: () => context.push('/rewards')),
                              _QuickChip(icon: Icons.photo_library_outlined, label: 'Community Setups', onTap: () => context.push('/community')),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Categories
                        _SectionHeader(title: 'Categories', action: 'See All', onAction: () => context.go('/categories')),
                        const SizedBox(height: 10),
                        categoriesAsync.when(
                          loading: () => const NexoraSkeletonBox(height: 86),
                          error: (e, _) => Text('Failed to load categories: $e'),
                          data: (cats) => SizedBox(
                            height: 92,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: cats.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 10),
                              itemBuilder: (_, i) {
                                final cat = cats[i];
                                return InkWell(
                                  onTap: () => context.push('/search?category=${cat.slug}'),
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    width: 112,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: NexoraColors.cardBackground,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: NexoraColors.border),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.memory_rounded, color: NexoraColors.primaryAccent, size: 22),
                                        const SizedBox(height: 6),
                                        Text(
                                          cat.name,
                                          maxLines: 2,
                                          textAlign: TextAlign.center,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Featured Gear
                        _SectionHeader(title: 'Featured & Trending Gear', action: 'Explore', onAction: () => context.push('/search')),
                        const SizedBox(height: 12),
                        productsAsync.when(
                          loading: () => const NexoraProductGridSkeleton(),
                          error: (e, _) => NexoraErrorState(
                            message: 'Unable to load catalogue: $e',
                            onRetry: () => ref.invalidate(allProductsProvider),
                          ),
                          data: (products) {
                            final featured = products.where((p) => p.isFeatured).toList();
                            final displayList = featured.isNotEmpty ? featured : products.take(6).toList();

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: displayList.length,
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: isTablet ? 4 : 2,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 0.65,
                                  ),
                                  itemBuilder: (_, i) => _buildCard(context, ref, displayList[i], wishlist),
                                ),
                                const SizedBox(height: 24),
                                _SectionHeader(title: 'Best Sellers & New Arrivals', action: 'View All', onAction: () => context.push('/search')),
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 278,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: products.length,
                                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                                    itemBuilder: (_, i) => SizedBox(
                                      width: 175,
                                      child: _buildCard(context, ref, products[i], wishlist),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 24),

                        // Community Setups Inspiration
                        _SectionHeader(
                          title: 'Gaming Setup Inspiration',
                          action: 'Gallery',
                          onAction: () => context.push('/community'),
                        ),
                        const SizedBox(height: 10),
                        setupsAsync.when(
                          loading: () => const NexoraSkeletonBox(height: 110),
                          error: (_, __) => const SizedBox.shrink(),
                          data: (setups) => setups.isEmpty
                              ? Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: NexoraColors.cardBackground,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: NexoraColors.border),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.desktop_windows_rounded, color: NexoraColors.secondaryAccent),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'Share your custom battlestation in the Nexora Community!',
                                          style: NexoraTypography.bodyMuted(),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () => context.push('/community'),
                                        child: const Text('Open'),
                                      ),
                                    ],
                                  ),
                                )
                              : SizedBox(
                                  height: 130,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: setups.length,
                                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                                    itemBuilder: (_, i) {
                                      final setup = setups[i];
                                      return InkWell(
                                        onTap: () => context.push('/community'),
                                        child: Container(
                                          width: 220,
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            color: NexoraColors.cardBackground,
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(color: NexoraColors.border),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(setup.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: NexoraTypography.titleSmall()),
                                              const SizedBox(height: 4),
                                              Text('by ${setup.ownerName}', style: NexoraTypography.bodyMuted()),
                                              const Spacer(),
                                              Text(
                                                '${setup.products.length} components • ₹${setup.totalPrice.toInt()}',
                                                style: const TextStyle(color: NexoraColors.primaryAccent, fontWeight: FontWeight.w700, fontSize: 12),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, WidgetRef ref, ProductModel product, List<ProductModel> wishlist) {
    final isWishlisted = wishlist.any((w) => w.id == product.id);
    return NexoraProductCard(
      product: product,
      isWishlisted: isWishlisted,
      onTap: () => context.push('/product/${product.id}'),
      onToggleWishlist: () => ref.read(wishlistProvider.notifier).toggle(product),
      onCompare: () {
        final msg = ref.read(comparisonProvider.notifier).add(product);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg ?? '${product.name} added to Comparison Arena')),
        );
      },
      onAddToCart: () async {
        final err = await ref.read(cartProvider.notifier).addItem(product);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(err ?? '${product.name} added to cart')),
          );
        }
      },
    );
  }
}

class _QuickChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickChip({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 16, color: NexoraColors.primaryAccent),
        label: Text(label),
        backgroundColor: NexoraColors.cardBackground,
        side: const BorderSide(color: NexoraColors.border),
        onPressed: onTap,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onAction;
  const _SectionHeader({required this.title, required this.action, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: NexoraTypography.headingMedium())),
        TextButton(onPressed: onAction, child: Text(action)),
      ],
    );
  }
}
