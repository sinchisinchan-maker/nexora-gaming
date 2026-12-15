import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/services/supabase_service.dart';

class UserAddress {
  final String id;
  final String fullName;
  final String phone;
  final String addressLine;
  final String city;
  final String stateName;
  final String postalCode;
  final String country;
  final bool isDefault;

  const UserAddress({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.addressLine,
    required this.city,
    required this.stateName,
    required this.postalCode,
    required this.country,
    required this.isDefault,
  });

  factory UserAddress.fromJson(Map<String, dynamic> json) => UserAddress(
        id: json['id'] as String,
        fullName: json['full_name'] as String,
        phone: json['phone'] as String,
        addressLine: json['address_line'] as String,
        city: json['city'] as String,
        stateName: json['state'] as String,
        postalCode: json['postal_code'] as String,
        country: json['country'] as String? ?? 'India',
        isDefault: json['is_default'] as bool? ?? false,
      );
}

class OrderModel {
  final String id;
  final String orderNumber;
  final double subtotal;
  final double discount;
  final double deliveryCharge;
  final double totalAmount;
  final String paymentMethod;
  final String paymentStatus;
  final String orderStatus;
  final DateTime createdAt;
  final String? trackingNumber;
  final String? courierName;
  final List<Map<String, dynamic>> items;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.subtotal,
    required this.discount,
    required this.deliveryCharge,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    required this.createdAt,
    this.trackingNumber,
    this.courierName,
    this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final shipments = json['shipments'] as List<dynamic>?;
    final shipment = (shipments != null && shipments.isNotEmpty)
        ? shipments.first as Map<String, dynamic>
        : null;
    return OrderModel(
      id: json['id'] as String,
      orderNumber: json['order_number'] as String,
      subtotal: double.tryParse(json['subtotal'].toString()) ?? 0,
      discount: double.tryParse(json['discount'].toString()) ?? 0,
      deliveryCharge: double.tryParse(json['delivery_charge'].toString()) ?? 0,
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0,
      paymentMethod: json['payment_method'] as String? ?? 'razorpay',
      paymentStatus: json['payment_status'] as String,
      orderStatus: json['order_status'] as String,
      createdAt: DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now(),
      trackingNumber: shipment?['tracking_number'] as String?,
      courierName: shipment?['courier_name'] as String?,
      items: ((json['order_items'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>(),
    );
  }
}

class OrdersRepository {
  final SupabaseClient _client;
  final Dio _dio;
  OrdersRepository(this._client, this._dio);

  Future<List<UserAddress>> fetchAddresses() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    final res = await _client
        .from('user_addresses')
        .select()
        .eq('user_id', userId)
        .order('is_default', ascending: false);
    return (res as List).map((e) => UserAddress.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<UserAddress> addAddress({
    required String fullName,
    required String phone,
    required String addressLine,
    required String city,
    required String stateName,
    required String postalCode,
    bool isDefault = false,
  }) async {
    final userId = _client.auth.currentUser!.id;
    if (isDefault) {
      await _client.from('user_addresses').update({'is_default': false}).eq('user_id', userId);
    }
    final res = await _client
        .from('user_addresses')
        .insert({
          'user_id': userId,
          'full_name': fullName,
          'phone': phone,
          'address_line': addressLine,
          'city': city,
          'state': stateName,
          'postal_code': postalCode,
          'is_default': isDefault,
        })
        .select()
        .single();
    return UserAddress.fromJson(res);
  }

  Future<Map<String, dynamic>> createOrder({
    required String addressId,
    required String paymentMethod,
    String? couponCode,
  }) async {
    final res = await _client.rpc('create_checkout_order', params: {
      'p_address_id': addressId,
      'p_payment_method': paymentMethod,
      if (couponCode != null) 'p_coupon_code': couponCode,
    });
    return Map<String, dynamic>.from(res as Map);
  }

  Future<Map<String, dynamic>> createRazorpayOrder(String orderId) async {
    final res = await _dio.post('/create-razorpay-order', data: {'order_id': orderId});
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> verifyRazorpayPayment({
    required String orderId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final res = await _dio.post('/verify-razorpay-payment', data: {
      'order_id': orderId,
      'razorpay_order_id': razorpayOrderId,
      'razorpay_payment_id': razorpayPaymentId,
      'razorpay_signature': razorpaySignature,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<List<OrderModel>> fetchOrders() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    final res = await _client
        .from('orders')
        .select('*, order_items(*), shipments(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (res as List).map((e) => OrderModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> cancelOrder(String orderId) async {
    await _client.rpc('cancel_customer_order', params: {'p_order_id': orderId});
  }

  Future<void> requestReturn({
    required String orderId,
    required String reason,
    required String description,
  }) async {
    final userId = _client.auth.currentUser!.id;
    await _client.from('return_requests').insert({
      'order_id': orderId,
      'user_id': userId,
      'reason': reason,
      'description': description,
    });
  }
}

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  return OrdersRepository(ref.watch(supabaseClientProvider), ref.watch(dioClientProvider));
});

final addressesProvider = FutureProvider<List<UserAddress>>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(ordersRepositoryProvider).fetchAddresses();
});

final ordersListProvider = FutureProvider<List<OrderModel>>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(ordersRepositoryProvider).fetchOrders();
});
