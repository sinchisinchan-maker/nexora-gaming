import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../../core/services/device_services.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/shared_widgets/nexora_button.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../../../core/validators/form_validators.dart';
import '../../cart/data/cart_provider.dart';
import '../../orders/data/orders_repository.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String? _selectedAddressId;
  String _paymentMethod = 'razorpay';
  bool _processing = false;
  late final Razorpay _razorpay;
  String? _pendingOrderId;
  String? _pendingOrderNumber;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onRazorpaySuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onRazorpayError);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _onRazorpaySuccess(PaymentSuccessResponse response) async {
    if (_pendingOrderId == null) return;
    setState(() => _processing = true);
    try {
      // Server-side cryptographic verification only — never mark paid from client callback alone
      await ref.read(ordersRepositoryProvider).verifyRazorpayPayment(
            orderId: _pendingOrderId!,
            razorpayOrderId: response.orderId ?? '',
            razorpayPaymentId: response.paymentId ?? '',
            razorpaySignature: response.signature ?? '',
          );
      await ref.read(cartProvider.notifier).loadCart();
      ref.invalidate(ordersListProvider);
      if (mounted) {
        context.go('/order-confirmation', extra: _pendingOrderNumber ?? 'Confirmed');
      }
    } catch (e) {
      _showError('Payment verification failed: $e');
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  void _onRazorpayError(PaymentFailureResponse response) {
    setState(() => _processing = false);
    _showError('Payment failed (${response.code}): ${response.message ?? 'Cancelled'}');
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: NexoraColors.error),
    );
  }

  Future<void> _placeOrder() async {
    if (_selectedAddressId == null) {
      _showError('Please select or add a delivery address');
      return;
    }

    final ok = await ref.read(biometricServiceProvider).authenticate(reason: 'Confirm Nexora Gaming order');
    if (!ok) {
      _showError('Authentication cancelled');
      return;
    }

    setState(() => _processing = true);
    try {
      final cart = ref.read(cartProvider);
      final orderRes = await ref.read(ordersRepositoryProvider).createOrder(
            addressId: _selectedAddressId!,
            paymentMethod: _paymentMethod,
            couponCode: cart.appliedCouponCode,
          );

      _pendingOrderId = orderRes['order_id'] as String;
      _pendingOrderNumber = orderRes['order_number'] as String;

      if (_paymentMethod == 'cod') {
        await ref.read(cartProvider.notifier).loadCart();
        ref.invalidate(ordersListProvider);
        if (mounted) {
          context.go('/order-confirmation', extra: _pendingOrderNumber);
        }
        return;
      }

      final rzpOrder = await ref.read(ordersRepositoryProvider).createRazorpayOrder(_pendingOrderId!);
      final user = SupabaseService.client.auth.currentUser;
      _razorpay.open({
        'key': rzpOrder['key_id'],
        'amount': rzpOrder['amount'],
        'name': 'NEXORA GAMING',
        'order_id': rzpOrder['razorpay_order_id'],
        'description': 'Order $_pendingOrderNumber',
        'prefill': {'email': user?.email ?? ''},
        'theme': {'color': '#B6FF3B'},
      });
    } catch (e) {
      _showError('Checkout failed: $e');
      if (mounted) setState(() => _processing = false);
    }
  }

  void _showAddAddressSheet() {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final lineCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final stateCtrl = TextEditingController();
    final pinCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: NexoraColors.cardBackground,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Add Delivery Address', style: NexoraTypography.headingMedium()),
                const SizedBox(height: 14),
                TextFormField(controller: nameCtrl, validator: (v) => FormValidators.requiredField(v, 'Full name'), decoration: const InputDecoration(labelText: 'Full Name')),
                const SizedBox(height: 10),
                TextFormField(controller: phoneCtrl, validator: FormValidators.phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile Number')),
                const SizedBox(height: 10),
                TextFormField(controller: lineCtrl, validator: (v) => FormValidators.requiredField(v, 'Address'), decoration: const InputDecoration(labelText: 'Street / Flat / Landmark')),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: TextFormField(controller: cityCtrl, validator: (v) => FormValidators.requiredField(v, 'City'), decoration: const InputDecoration(labelText: 'City'))),
                    const SizedBox(width: 10),
                    Expanded(child: TextFormField(controller: stateCtrl, validator: (v) => FormValidators.requiredField(v, 'State'), decoration: const InputDecoration(labelText: 'State'))),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(controller: pinCtrl, validator: FormValidators.postalCode, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'PIN Code')),
                const SizedBox(height: 16),
                NexoraButton(
                  label: 'SAVE ADDRESS',
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final saved = await ref.read(ordersRepositoryProvider).addAddress(
                          fullName: nameCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          addressLine: lineCtrl.text.trim(),
                          city: cityCtrl.text.trim(),
                          stateName: stateCtrl.text.trim(),
                          postalCode: pinCtrl.text.trim(),
                          isDefault: true,
                        );
                    ref.invalidate(addressesProvider);
                    if (!mounted) return;
                    setState(() => _selectedAddressId = saved.id);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final addressesAsync = ref.watch(addressesProvider);
    final cart = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('1. Delivery Address', style: NexoraTypography.titleSmall()),
              TextButton.icon(onPressed: _showAddAddressSheet, icon: const Icon(Icons.add), label: const Text('Add New')),
            ],
          ),
          addressesAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('$e'),
            data: (addresses) {
              if (_selectedAddressId == null && addresses.isNotEmpty) {
                _selectedAddressId = addresses.first.id;
              }
              if (addresses.isEmpty) {
                return OutlinedButton(onPressed: _showAddAddressSheet, child: const Text('Add your first address'));
              }
              return Column(
                children: addresses
                    .map((a) => RadioListTile<String>(
                          value: a.id,
                          groupValue: _selectedAddressId,
                          onChanged: (v) => setState(() => _selectedAddressId = v),
                          title: Text('${a.fullName} • ${a.phone}'),
                          subtitle: Text('${a.addressLine}, ${a.city}, ${a.stateName} - ${a.postalCode}'),
                        ))
                    .toList(),
              );
            },
          ),
          const Divider(height: 28),
          Text('2. Payment Method', style: NexoraTypography.titleSmall()),
          RadioListTile<String>(
            value: 'razorpay',
            groupValue: _paymentMethod,
            onChanged: (v) => setState(() => _paymentMethod = v!),
            title: const Text('UPI / Cards / NetBanking (Razorpay)'),
            subtitle: const Text('Server-verified instant payment + XP rewards'),
          ),
          RadioListTile<String>(
            value: 'cod',
            groupValue: _paymentMethod,
            onChanged: (v) => setState(() => _paymentMethod = v!),
            title: const Text('Cash on Delivery (COD)'),
          ),
          const Divider(height: 28),
          Text('3. Order Summary', style: NexoraTypography.titleSmall()),
          const SizedBox(height: 10),
          ListTile(
            tileColor: NexoraColors.cardBackground,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: NexoraColors.border)),
            title: Text('${cart.itemCount} Items'),
            trailing: Text(CurrencyFormatter.formatInr(cart.total), style: NexoraTypography.headingMedium(color: NexoraColors.primaryAccent)),
          ),
          const SizedBox(height: 24),
          NexoraButton(
            label: _paymentMethod == 'cod' ? 'PLACE COD ORDER' : 'PAY NOW (${CurrencyFormatter.formatInr(cart.total)})',
            isLoading: _processing,
            onPressed: cart.items.isEmpty ? null : _placeOrder,
          ),
        ],
      ),
    );
  }
}

class OrderConfirmationScreen extends StatelessWidget {
  final String orderNumber;
  const OrderConfirmationScreen({super.key, required this.orderNumber});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded, color: NexoraColors.success, size: 80),
                const SizedBox(height: 18),
                Text('Order Confirmed!', style: NexoraTypography.displayLarge()),
                const SizedBox(height: 8),
                Text('Order #$orderNumber has been locked in.', style: NexoraTypography.bodyMuted(), textAlign: TextAlign.center),
                const SizedBox(height: 28),
                NexoraButton(label: 'TRACK ORDER', onPressed: () => context.go('/orders')),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: () => context.go('/home'), child: const Text('Back to Store')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
