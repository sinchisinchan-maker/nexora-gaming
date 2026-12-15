import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/shared_widgets/nexora_product_card.dart';
import '../../../core/shared_widgets/nexora_skeleton.dart';
import '../../../core/shared_widgets/nexora_state_views.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/utilities/natural_search_parser.dart';
import '../../cart/data/cart_provider.dart';
import '../../products/data/product_repository.dart';
import '../../products/domain/product_model.dart';
import '../../wishlist/data/wishlist_comparison_providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final String? initialCategory;
  const SearchScreen({super.key, this.initialCategory});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchCtrl = TextEditingController();
  String? _selectedCategory;
  double? _maxPrice;
  double? _minRating;
  bool _inStockOnly = false;
  bool _discountedOnly = false;
  String _sortBy = 'featured';
  List<String> _recentSearches = [];
  List<ProductModel> _results = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _loadRecent();
    _runSearch();
  }

  Future<void> _loadRecent() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _recentSearches = prefs.getStringList('recent_searches') ?? []);
  }

  Future<void> _saveRecent(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final updated = [trimmed, ..._recentSearches.where((q) => q != trimmed)].take(6).toList();
    await prefs.setStringList('recent_searches', updated);
    setState(() => _recentSearches = updated);
  }

  Future<void> _runSearch() async {
    setState(() => _loading = true);
    final raw = _searchCtrl.text.trim();
    final parsed = NaturalSearchParser.parse(raw);

    if (raw.isNotEmpty) {
      await _saveRecent(raw);
    }

    final products = await ref.read(productRepositoryProvider).fetchProducts(
          categorySlug: _selectedCategory ?? parsed.categoryHint,
          searchQuery: parsed.keywords.isEmpty ? null : parsed.keywords,
          maxPrice: _maxPrice ?? parsed.maxPrice,
          minPrice: parsed.minPrice,
          minRating: _minRating,
          inStockOnly: _inStockOnly,
          discountedOnly: _discountedOnly,
          sortBy: _sortBy,
        );

    if (mounted) {
      setState(() {
        _results = products;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final wishlist = ref.watch(wishlistProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchCtrl,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _runSearch(),
          decoration: InputDecoration(
            hintText: 'Search e.g. "Gaming mouse under ₹2000"',
            border: InputBorder.none,
            suffixIcon: IconButton(
              icon: const Icon(Icons.search_rounded, color: NexoraColors.primaryAccent),
              onPressed: _runSearch,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('In Stock'),
                  selected: _inStockOnly,
                  onSelected: (v) {
                    setState(() => _inStockOnly = v);
                    _runSearch();
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('On Sale'),
                  selected: _discountedOnly,
                  onSelected: (v) {
                    setState(() => _discountedOnly = v);
                    _runSearch();
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('4.5★+'),
                  selected: _minRating == 4.5,
                  onSelected: (v) {
                    setState(() => _minRating = v ? 4.5 : null);
                    _runSearch();
                  },
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _sortBy,
                  dropdownColor: NexoraColors.cardBackground,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 'featured', child: Text('Featured')),
                    DropdownMenuItem(value: 'price_asc', child: Text('Price: Low-High')),
                    DropdownMenuItem(value: 'price_desc', child: Text('Price: High-Low')),
                    DropdownMenuItem(value: 'rating', child: Text('Top Rated')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _sortBy = v);
                      _runSearch();
                    }
                  },
                ),
                if (_selectedCategory != null || _maxPrice != null)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedCategory = null;
                        _maxPrice = null;
                        _minRating = null;
                        _inStockOnly = false;
                        _discountedOnly = false;
                        _searchCtrl.clear();
                      });
                      _runSearch();
                    },
                    child: const Text('Reset'),
                  ),
              ],
            ),
          ),

          if (_recentSearches.isNotEmpty && _searchCtrl.text.isEmpty)
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _recentSearches.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ActionChip(
                  label: Text(_recentSearches[i], style: const TextStyle(fontSize: 12)),
                  onPressed: () {
                    _searchCtrl.text = _recentSearches[i];
                    _runSearch();
                  },
                ),
              ),
            ),

          Expanded(
            child: _loading
                ? const Padding(padding: EdgeInsets.all(16), child: NexoraProductGridSkeleton())
                : _results.isEmpty
                    ? NexoraEmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No Gear Matched',
                        subtitle: 'Try loosening price filters or searching by category/brand.',
                        actionLabel: 'Reset Search',
                        onAction: () {
                          _searchCtrl.clear();
                          setState(() {
                            _selectedCategory = null;
                            _maxPrice = null;
                            _minRating = null;
                          });
                          _runSearch();
                        },
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _results.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.65,
                        ),
                        itemBuilder: (_, i) {
                          final product = _results[i];
                          return NexoraProductCard(
                            product: product,
                            isWishlisted: wishlist.any((w) => w.id == product.id),
                            onTap: () => context.push('/product/${product.id}'),
                            onToggleWishlist: () => ref.read(wishlistProvider.notifier).toggle(product),
                            onAddToCart: () async {
                              final err = await ref.read(cartProvider.notifier).addItem(product);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(err ?? '${product.name} added to cart')),
                                );
                              }
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class BarcodeScannerScreen extends ConsumerStatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  ConsumerState<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends ConsumerState<BarcodeScannerScreen> {
  bool _handled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Product SKU / QR')),
      body: MobileScanner(
        onDetect: (capture) async {
          if (_handled) return;
          final code = capture.barcodes.isEmpty ? null : capture.barcodes.first.rawValue;
          if (code == null || code.isEmpty) return;
          _handled = true;

          final product = await ref.read(productRepositoryProvider).fetchProductBySku(code.trim());
          if (!context.mounted) return;
          if (product != null) {
            context.pushReplacement('/product/${product.id}');
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('No matching SKU found for "$code"')),
            );
            _handled = false;
          }
        },
      ),
    );
  }
}
