import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/supabase_service.dart';
import '../../products/domain/product_model.dart';

class WishlistNotifier extends StateNotifier<List<ProductModel>> {
  final SupabaseClient _client;
  WishlistNotifier(this._client) : super(const []) {
    loadWishlist();
  }

  Future<String?> _ensureWishlistId() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    final existing = await _client.from('wishlists').select('id').eq('user_id', userId).maybeSingle();
    if (existing != null) return existing['id'] as String;
    final created = await _client.from('wishlists').insert({'user_id': userId}).select('id').single();
    return created['id'] as String;
  }

  Future<void> loadWishlist() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      state = const [];
      return;
    }
    try {
      final wishlistId = await _ensureWishlistId();
      if (wishlistId == null) return;
      final res = await _client.from('wishlist_items').select('''
        product:products(
          id, category_id, brand_id, name, slug, description, price, original_price,
          sku, stock_quantity, rating, warranty, is_featured,
          category:categories(name, slug),
          brand:brands(name),
          images:product_images(image_url, display_order)
        )
      ''').eq('wishlist_id', wishlistId);

      state = (res as List)
          .map((e) => ProductModel.fromJson((e as Map<String, dynamic>)['product'] as Map<String, dynamic>))
          .toList();
    } catch (_) {}
  }

  bool isWishlisted(String productId) => state.any((p) => p.id == productId);

  Future<void> toggle(ProductModel product) async {
    final wishlistId = await _ensureWishlistId();
    if (wishlistId == null) return;
    if (isWishlisted(product.id)) {
      await _client
          .from('wishlist_items')
          .delete()
          .eq('wishlist_id', wishlistId)
          .eq('product_id', product.id);
    } else {
      await _client.from('wishlist_items').insert({
        'wishlist_id': wishlistId,
        'product_id': product.id,
      });
    }
    await loadWishlist();
  }

  Future<void> subscribeStockAlert(String productId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    await _client.from('stock_alerts').upsert({
      'user_id': userId,
      'product_id': productId,
      'is_notified': false,
    });
  }
}

final wishlistProvider = StateNotifierProvider<WishlistNotifier, List<ProductModel>>((ref) {
  ref.watch(authStateProvider);
  return WishlistNotifier(ref.watch(supabaseClientProvider));
});

class ComparisonNotifier extends StateNotifier<List<ProductModel>> {
  ComparisonNotifier() : super(const []);

  String? add(ProductModel product) {
    if (state.any((p) => p.id == product.id)) return 'Already in Comparison Arena';
    if (state.length >= AppConstants.maxComparisonProducts) {
      return 'Compare up to ${AppConstants.maxComparisonProducts} products at once';
    }
    state = [...state, product];
    return null;
  }

  void remove(String productId) {
    state = state.where((p) => p.id != productId).toList();
  }

  void clear() {
    state = const [];
  }
}

final comparisonProvider = StateNotifierProvider<ComparisonNotifier, List<ProductModel>>((ref) {
  return ComparisonNotifier();
});
