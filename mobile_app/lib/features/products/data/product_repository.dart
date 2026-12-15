import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/supabase_service.dart';
import '../domain/product_model.dart';

class ProductRepository {
  final SupabaseClient _client;
  ProductRepository(this._client);

  static const _selectFields = '''
    id, category_id, brand_id, name, slug, description, price, original_price,
    sku, stock_quantity, rating, warranty, is_featured,
    category:categories(name, slug),
    brand:brands(name),
    images:product_images(image_url, display_order),
    variants:product_variants(id, variant_name, variant_value, additional_price, stock_quantity),
    specifications:product_specifications(specification_name, specification_value)
  ''';

  Future<List<CategoryModel>> fetchCategories() async {
    final res = await _client
        .from('categories')
        .select('id, name, slug, description, image_url')
        .eq('is_active', true)
        .order('name');
    return (res as List).map((e) => CategoryModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<String>> fetchBrands() async {
    final res = await _client.from('brands').select('name').order('name');
    return (res as List).map((e) => e['name'] as String).toList();
  }

  Future<List<ProductModel>> fetchProducts({
    String? categorySlug,
    String? searchQuery,
    double? maxPrice,
    double? minPrice,
    double? minRating,
    bool inStockOnly = false,
    bool discountedOnly = false,
    String sortBy = 'featured',
  }) async {
    var query = _client.from('products').select(_selectFields).eq('is_active', true);

    if (inStockOnly) {
      query = query.gt('stock_quantity', 0);
    }
    if (minPrice != null) {
      query = query.gte('price', minPrice);
    }
    if (maxPrice != null) {
      query = query.lte('price', maxPrice);
    }
    if (minRating != null) {
      query = query.gte('rating', minRating);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      query = query.or('name.ilike.%${searchQuery.trim()}%,description.ilike.%${searchQuery.trim()}%');
    }

    final res = await query;
    var items = (res as List).map((e) => ProductModel.fromJson(e as Map<String, dynamic>)).toList();

    if (categorySlug != null && categorySlug.isNotEmpty) {
      items = items.where((p) => p.categorySlug == categorySlug).toList();
    }
    if (discountedOnly) {
      items = items.where((p) => p.originalPrice != null && p.originalPrice! > p.price).toList();
    }

    switch (sortBy) {
      case 'price_asc':
        items.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        items.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating':
        items.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      default:
        items.sort((a, b) => (b.isFeatured ? 1 : 0).compareTo(a.isFeatured ? 1 : 0));
    }

    return items;
  }

  Future<ProductModel?> fetchProductById(String id) async {
    final res = await _client.from('products').select(_selectFields).eq('id', id).maybeSingle();
    if (res == null) return null;
    return ProductModel.fromJson(res);
  }

  Future<ProductModel?> fetchProductBySku(String sku) async {
    final res = await _client.from('products').select(_selectFields).eq('sku', sku).maybeSingle();
    if (res == null) return null;
    return ProductModel.fromJson(res);
  }

  Future<List<ProductReview>> fetchReviews(String productId) async {
    final res = await _client
        .from('product_reviews')
        .select('id, user_id, rating, review_text, image_urls, created_at, profile:profiles(full_name)')
        .eq('product_id', productId)
        .order('created_at', ascending: false);
    return (res as List).map((e) => ProductReview.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> trackView(String productId) async {
    final userId = _client.auth.currentUser?.id;
    await _client.from('product_views').insert({
      'product_id': productId,
      if (userId != null) 'user_id': userId,
    });
  }

  Future<void> submitReview({
    required String productId,
    required String orderId,
    required int rating,
    required String reviewText,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('Sign in required');
    await _client.from('product_reviews').insert({
      'user_id': userId,
      'product_id': productId,
      'order_id': orderId,
      'rating': rating,
      'review_text': reviewText,
    });
  }
}

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.watch(supabaseClientProvider));
});

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) {
  return ref.watch(productRepositoryProvider).fetchCategories();
});

final allProductsProvider = FutureProvider<List<ProductModel>>((ref) {
  return ref.watch(productRepositoryProvider).fetchProducts();
});

final productDetailProvider = FutureProvider.family<ProductModel?, String>((ref, id) {
  return ref.watch(productRepositoryProvider).fetchProductById(id);
});

final productReviewsProvider = FutureProvider.family<List<ProductReview>, String>((ref, id) {
  return ref.watch(productRepositoryProvider).fetchReviews(id);
});
