import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/supabase_service.dart';
import '../../products/domain/product_model.dart';

class CartItemModel {
  final String id;
  final String productId;
  final String? variantId;
  final int quantity;
  final ProductModel product;
  final ProductVariant? variant;

  const CartItemModel({
    required this.id,
    required this.productId,
    this.variantId,
    required this.quantity,
    required this.product,
    this.variant,
  });

  double get unitPrice => product.price + (variant?.additionalPrice ?? 0);
  double get lineTotal => unitPrice * quantity;
  int get availableStock => variant?.stockQuantity ?? product.stockQuantity;
}

class CartState {
  final List<CartItemModel> items;
  final String? appliedCouponCode;
  final double discount;
  final bool isLoading;

  const CartState({
    this.items = const [],
    this.appliedCouponCode,
    this.discount = 0,
    this.isLoading = false,
  });

  double get subtotal => items.fold(0, (sum, item) => sum + item.lineTotal);
  double get deliveryCharge =>
      items.isEmpty || (subtotal - discount) >= AppConstants.freeShippingThreshold
          ? 0
          : AppConstants.standardDeliveryCharge;
  double get total => (subtotal - discount + deliveryCharge).clamp(0, double.infinity);
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  CartState copyWith({
    List<CartItemModel>? items,
    String? appliedCouponCode,
    double? discount,
    bool? isLoading,
    bool clearCoupon = false,
  }) {
    return CartState(
      items: items ?? this.items,
      appliedCouponCode: clearCoupon ? null : (appliedCouponCode ?? this.appliedCouponCode),
      discount: clearCoupon ? 0 : (discount ?? this.discount),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class CartController extends StateNotifier<CartState> {
  final SupabaseClient _client;

  CartController(this._client) : super(const CartState()) {
    loadCart();
  }

  Future<String?> _ensureCartId() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    final existing = await _client.from('carts').select('id').eq('user_id', userId).maybeSingle();
    if (existing != null) return existing['id'] as String;
    final created = await _client.from('carts').insert({'user_id': userId}).select('id').single();
    return created['id'] as String;
  }

  Future<void> loadCart() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      state = const CartState();
      return;
    }

    state = state.copyWith(isLoading: true);
    try {
      final cartId = await _ensureCartId();
      if (cartId == null) return;

      final res = await _client.from('cart_items').select('''
        id, product_id, variant_id, quantity,
        product:products(
          id, category_id, brand_id, name, slug, description, price, original_price,
          sku, stock_quantity, rating, warranty, is_featured,
          category:categories(name, slug),
          brand:brands(name),
          images:product_images(image_url, display_order),
          variants:product_variants(id, variant_name, variant_value, additional_price, stock_quantity)
        )
      ''').eq('cart_id', cartId);

      final parsed = (res as List).map((row) {
        final map = row as Map<String, dynamic>;
        final product = ProductModel.fromJson(map['product'] as Map<String, dynamic>);
        final variantId = map['variant_id'] as String?;
        ProductVariant? variant;
        if (variantId != null) {
          final matches = product.variants.where((v) => v.id == variantId);
          variant = matches.isEmpty ? null : matches.first;
        }
        return CartItemModel(
          id: map['id'] as String,
          productId: map['product_id'] as String,
          variantId: variantId,
          quantity: (map['quantity'] as num).toInt(),
          product: product,
          variant: variant,
        );
      }).toList();

      state = state.copyWith(items: parsed, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<String?> addItem(ProductModel product, {ProductVariant? variant, int quantity = 1}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return 'Please sign in to add items to your cart';

    final maxStock = variant?.stockQuantity ?? product.stockQuantity;
    if (maxStock <= 0) return 'This item is currently out of stock';

    final cartId = await _ensureCartId();
    if (cartId == null) return 'Unable to initialize cart';

    final existingList = state.items
        .where((i) => i.productId == product.id && i.variantId == variant?.id);
    final existing = existingList.isEmpty ? null : existingList.first;

    final nextQty = (existing?.quantity ?? 0) + quantity;
    if (nextQty > maxStock) return 'Only $maxStock units available in stock';

    if (existing != null) {
      await _client.from('cart_items').update({'quantity': nextQty}).eq('id', existing.id);
    } else {
      await _client.from('cart_items').insert({
        'cart_id': cartId,
        'product_id': product.id,
        if (variant != null) 'variant_id': variant.id,
        'quantity': quantity,
      });
    }

    await loadCart();
    return null;
  }

  Future<void> updateQuantity(CartItemModel item, int quantity) async {
    if (quantity <= 0) {
      await removeItem(item.id);
      return;
    }
    if (quantity > item.availableStock) return;
    await _client.from('cart_items').update({'quantity': quantity}).eq('id', item.id);
    await loadCart();
  }

  Future<void> removeItem(String cartItemId) async {
    await _client.from('cart_items').delete().eq('id', cartItemId);
    await loadCart();
  }

  Future<String?> applyCoupon(String code) async {
    final trimmed = code.trim().toUpperCase();
    if (trimmed.isEmpty) return 'Enter a coupon code';

    final coupon = await _client
        .from('coupons')
        .select()
        .ilike('code', trimmed)
        .eq('is_active', true)
        .maybeSingle();

    if (coupon == null) return 'Coupon not found or inactive';

    final expiry = DateTime.tryParse(coupon['expiry_date'].toString());
    if (expiry != null && expiry.isBefore(DateTime.now())) {
      return 'This coupon has expired';
    }

    final minOrder = double.tryParse(coupon['minimum_order_amount'].toString()) ?? 0;
    if (state.subtotal < minOrder) {
      return 'Minimum order ₹${minOrder.toInt()} required';
    }

    final type = coupon['discount_type'] as String;
    final val = double.tryParse(coupon['discount_value'].toString()) ?? 0;
    final maxDiscount = coupon['maximum_discount'] != null
        ? double.tryParse(coupon['maximum_discount'].toString())
        : null;

    double discount = type == 'percentage' ? (state.subtotal * val / 100) : val;
    if (maxDiscount != null && discount > maxDiscount) discount = maxDiscount;
    if (discount > state.subtotal) discount = state.subtotal;

    state = state.copyWith(appliedCouponCode: trimmed, discount: discount);
    return null;
  }

  void clearCoupon() {
    state = state.copyWith(clearCoupon: true);
  }
}

final cartProvider = StateNotifierProvider<CartController, CartState>((ref) {
  ref.watch(authStateProvider);
  return CartController(ref.watch(supabaseClientProvider));
});
