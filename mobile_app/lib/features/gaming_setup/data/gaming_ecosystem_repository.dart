import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/services/supabase_service.dart';
import '../../products/domain/product_model.dart';

class GamingSetupModel {
  final String id;
  final String userId;
  final String ownerName;
  final String title;
  final String? description;
  final double totalPrice;
  final String visibility;
  final String? imageUrl;
  final List<ProductModel> products;

  const GamingSetupModel({
    required this.id,
    required this.userId,
    required this.ownerName,
    required this.title,
    this.description,
    required this.totalPrice,
    required this.visibility,
    this.imageUrl,
    this.products = const [],
  });

  factory GamingSetupModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profile'] as Map<String, dynamic>?;
    final rawItems = (json['items'] as List<dynamic>? ?? []);
    final products = rawItems
        .map((e) => (e as Map<String, dynamic>)['product'])
        .whereType<Map<String, dynamic>>()
        .map(ProductModel.fromJson)
        .toList();

    return GamingSetupModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      ownerName: (profile?['full_name'] as String?)?.isNotEmpty == true
          ? profile!['full_name'] as String
          : 'Nexora Builder',
      title: json['title'] as String,
      description: json['description'] as String?,
      totalPrice: double.tryParse(json['total_price'].toString()) ?? 0,
      visibility: json['visibility'] as String? ?? 'public',
      imageUrl: json['image_url'] as String?,
      products: products,
    );
  }
}

class GamingEcosystemRepository {
  final SupabaseClient _client;
  final Dio _dio;
  GamingEcosystemRepository(this._client, this._dio);

  Future<List<Map<String, dynamic>>> fetchActiveFlashSales() async {
    final now = DateTime.now().toUtc().toIso8601String();
    final res = await _client
        .from('flash_sales')
        .select()
        .eq('is_active', true)
        .lte('start_time', now)
        .gte('end_time', now);
    return (res as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> fetchBundles() async {
    final res = await _client.from('product_bundles').select('''
      *,
      items:bundle_items(
        quantity,
        product:products(
          id, category_id, brand_id, name, slug, description, price, original_price,
          sku, stock_quantity, rating, warranty, is_featured,
          category:categories(name, slug),
          brand:brands(name),
          images:product_images(image_url, display_order)
        )
      )
    ''').eq('is_active', true);
    return (res as List).cast<Map<String, dynamic>>();
  }

  Future<List<GamingSetupModel>> fetchCommunitySetups() async {
    final res = await _client.from('gaming_setups').select('''
      *,
      profile:profiles(full_name),
      items:gaming_setup_items(
        quantity,
        product:products(
          id, category_id, brand_id, name, slug, description, price, original_price,
          sku, stock_quantity, rating, warranty, is_featured,
          category:categories(name, slug),
          brand:brands(name),
          images:product_images(image_url, display_order)
        )
      )
    ''').inFilter('visibility', ['public', 'approved']).order('created_at', ascending: false);

    return (res as List).map((e) => GamingSetupModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveGamingSetup({
    required String title,
    required String description,
    required String visibility,
    required List<ProductModel> products,
    File? imageFile,
  }) async {
    final userId = _client.auth.currentUser!.id;
    String? imageUrl;
    if (imageFile != null) {
      final path = '$userId/setup_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await _client.storage.from('gaming_setups').upload(path, imageFile);
      imageUrl = _client.storage.from('gaming_setups').getPublicUrl(path);
    }

    final totalPrice = products.fold<double>(0, (sum, p) => sum + p.price);
    final setup = await _client
        .from('gaming_setups')
        .insert({
          'user_id': userId,
          'title': title,
          'description': description,
          'total_price': totalPrice,
          'visibility': visibility,
          if (imageUrl != null) 'image_url': imageUrl,
        })
        .select('id')
        .single();

    if (products.isNotEmpty) {
      await _client.from('gaming_setup_items').insert(
        products
            .map((p) => {
                  'setup_id': setup['id'],
                  'product_id': p.id,
                  'quantity': 1,
                })
            .toList(),
      );
    }
  }

  Future<void> reportSetup({required String setupId, required String reason}) async {
    final userId = _client.auth.currentUser!.id;
    await _client.from('setup_gallery_reports').insert({
      'setup_id': setupId,
      'reporter_id': userId,
      'reason': reason,
    });
  }

  Future<Map<String, dynamic>> recommendGear({
    required double budget,
    required String games,
    required String platform,
    required List<String> equipment,
    required String performance,
    String prompt = '',
  }) async {
    try {
      final res = await _dio.post('/ai-gear-recommender', data: {
        'budget': budget,
        'games': games,
        'platform': platform,
        'equipment': equipment,
        'performance': performance,
        'prompt': prompt,
      });
      return Map<String, dynamic>.from(res.data as Map);
    } catch (_) {
      // Local rule-based fallback using live Supabase products if Edge Function is unreachable
      final productsRes = await _client
          .from('products')
          .select('''
            id, category_id, brand_id, name, slug, description, price, original_price,
            sku, stock_quantity, rating, warranty, is_featured,
            category:categories(name, slug),
            brand:brands(name),
            images:product_images(image_url, display_order)
          ''')
          .eq('is_active', true)
          .gt('stock_quantity', 0)
          .lte('price', budget)
          .order('rating', ascending: false);

      final items = (productsRes as List)
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final selected = <ProductModel>[];
      final usedCats = <String>{};
      double total = 0;

      for (final p in items) {
        if (usedCats.contains(p.categorySlug)) continue;
        if (total + p.price <= budget) {
          selected.add(p);
          usedCats.add(p.categorySlug);
          total += p.price;
        }
        if (selected.length >= 4) break;
      }

      return {
        'source': 'local_fallback',
        'summary':
            'Rule-based loadout for $games ($platform, $performance) within ₹${budget.toInt()}:',
        'total_price': total,
        'recommendations': selected
            .map((p) => {
                  'product_id': p.id,
                  'name': p.name,
                  'price': p.price,
                  'category': p.categoryName,
                  'image_url': p.primaryImage,
                  'reason': '${p.brandName} rated ${p.rating.toStringAsFixed(1)}★ for $performance play.',
                })
            .toList(),
        'alternatives': items
            .where((p) => !selected.any((s) => s.id == p.id))
            .take(3)
            .map((p) => {
                  'product_id': p.id,
                  'name': p.name,
                  'price': p.price,
                  'category': p.categoryName,
                  'image_url': p.primaryImage,
                })
            .toList(),
      };
    }
  }
}

final gamingEcosystemRepoProvider = Provider<GamingEcosystemRepository>((ref) {
  return GamingEcosystemRepository(ref.watch(supabaseClientProvider), ref.watch(dioClientProvider));
});

final flashSalesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(gamingEcosystemRepoProvider).fetchActiveFlashSales();
});

final bundlesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(gamingEcosystemRepoProvider).fetchBundles();
});

final communitySetupsProvider = FutureProvider<List<GamingSetupModel>>((ref) {
  return ref.watch(gamingEcosystemRepoProvider).fetchCommunitySetups();
});
