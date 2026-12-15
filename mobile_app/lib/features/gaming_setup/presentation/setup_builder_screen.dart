import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/shared_widgets/nexora_button.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../../cart/data/cart_provider.dart';
import '../../products/data/product_repository.dart';
import '../../products/domain/product_model.dart';
import '../data/gaming_ecosystem_repository.dart';

class SetupBuilderScreen extends ConsumerStatefulWidget {
  const SetupBuilderScreen({super.key});

  @override
  ConsumerState<SetupBuilderScreen> createState() => _SetupBuilderScreenState();
}

class _SetupBuilderScreenState extends ConsumerState<SetupBuilderScreen> {
  static const _slots = [
    (key: 'rig', label: 'Gaming Laptop / Desktop', slugs: ['gaming-laptops', 'gaming-desktops']),
    (key: 'monitor', label: 'Gaming Monitor', slugs: ['gaming-monitors']),
    (key: 'keyboard', label: 'Gaming Keyboard', slugs: ['gaming-keyboards']),
    (key: 'mouse', label: 'Gaming Mouse', slugs: ['gaming-mice']),
    (key: 'headset', label: 'Gaming Headset', slugs: ['gaming-headsets']),
    (key: 'chair', label: 'Gaming Chair', slugs: ['gaming-chairs']),
    (key: 'accessories', label: 'Desk & Accessories', slugs: ['gaming-accessories', 'gaming-controllers']),
  ];

  final Map<String, ProductModel> _selected = {};
  bool _saving = false;

  double get _totalPrice => _selected.values.fold(0, (sum, p) => sum + p.price);

  void _applyPreset(String tier, List<ProductModel> products) {
    final next = <String, ProductModel>{};
    for (final slot in _slots) {
      final candidates = products.where((p) => slot.slugs.contains(p.categorySlug) && p.stockQuantity > 0).toList()
        ..sort((a, b) => a.price.compareTo(b.price));
      if (candidates.isEmpty) continue;
      if (tier == 'Budget') {
        next[slot.key] = candidates.first;
      } else if (tier == 'Competitive') {
        next[slot.key] = candidates[candidates.length > 1 ? 1 : 0];
      } else if (tier == 'Streamer') {
        next[slot.key] = candidates.last;
      } else {
        next[slot.key] = candidates.last;
      }
    }
    setState(() {
      _selected
        ..clear()
        ..addAll(next);
    });
  }

  void _pickComponent(String slotKey, String label, List<String> slugs, List<ProductModel> products) {
    final options = products.where((p) => slugs.contains(p.categorySlug)).toList();
    showModalBottomSheet(
      context: context,
      backgroundColor: NexoraColors.cardBackground,
      builder: (ctx) => ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: options.length,
        itemBuilder: (_, i) {
          final p = options[i];
          return ListTile(
            title: Text(p.name),
            subtitle: Text('${p.brandName} • ${p.rating.toStringAsFixed(1)}★'),
            trailing: Text(CurrencyFormatter.formatInr(p.price), style: const TextStyle(color: NexoraColors.primaryAccent, fontWeight: FontWeight.w700)),
            onTap: () {
              setState(() => _selected[slotKey] = p);
              Navigator.pop(ctx);
            },
          );
        },
      ),
    );
  }

  Future<void> _saveSetup() async {
    if (_selected.isEmpty) return;
    final titleCtrl = TextEditingController(text: 'My Nexora Battlestation');
    final descCtrl = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: NexoraColors.cardBackground,
        title: const Text('Save Gaming Setup'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Setup Name')),
            const SizedBox(height: 10),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );

    if (confirm != true) return;
    setState(() => _saving = true);
    try {
      await ref.read(gamingEcosystemRepoProvider).saveGamingSetup(
            title: titleCtrl.text.trim(),
            description: descCtrl.text.trim(),
            visibility: 'public',
            products: _selected.values.toList(),
          );
      ref.invalidate(communitySetupsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Setup saved & published to community!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sign in to save setup: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addAllToCart() async {
    for (final p in _selected.values) {
      await ref.read(cartProvider.notifier).addItem(p);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added ${_selected.length} setup components to cart!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(allProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gaming Setup Builder'),
        actions: [
          if (_selected.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.share_rounded),
              onPressed: () {
                final summary = _selected.values.map((p) => '• ${p.name} (${CurrencyFormatter.formatInr(p.price)})').join('\n');
                Share.share('My NEXORA GAMING Setup (${CurrencyFormatter.formatInr(_totalPrice)}):\n$summary');
              },
            ),
        ],
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (products) => Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: ['Budget', 'Competitive', 'Streamer', 'Ultimate']
                    .map(
                      (tier) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          avatar: const Icon(Icons.auto_fix_high, size: 16, color: NexoraColors.primaryAccent),
                          label: Text('$tier Gamer'),
                          onPressed: () => _applyPreset(tier, products),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _slots.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final slot = _slots[i];
                  final picked = _selected[slot.key];
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: NexoraColors.cardBackground,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: picked != null ? NexoraColors.primaryAccent.withValues(alpha: 0.6) : NexoraColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(slot.label, style: NexoraTypography.bodyMuted()),
                              const SizedBox(height: 4),
                              Text(
                                picked?.name ?? 'Tap to select component',
                                style: NexoraTypography.titleSmall(),
                              ),
                              if (picked != null)
                                Text(CurrencyFormatter.formatInr(picked.price), style: const TextStyle(color: NexoraColors.primaryAccent, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                        if (picked != null)
                          IconButton(
                            icon: const Icon(Icons.close, color: NexoraColors.error),
                            onPressed: () => setState(() => _selected.remove(slot.key)),
                          ),
                        OutlinedButton(
                          onPressed: () => _pickComponent(slot.key, slot.label, slot.slugs, products),
                          child: Text(picked == null ? 'Select' : 'Replace'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: NexoraColors.secondaryBackground,
                border: Border(top: BorderSide(color: NexoraColors.border)),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${_selected.length} Components Selected', style: NexoraTypography.bodyMuted()),
                        Text(CurrencyFormatter.formatInr(_totalPrice), style: NexoraTypography.headingMedium(color: NexoraColors.primaryAccent)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _selected.isEmpty || _saving ? null : _saveSetup,
                            child: Text(_saving ? 'Saving...' : 'Save Setup'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: NexoraButton(
                            label: 'ADD SETUP TO CART',
                            onPressed: _selected.isEmpty ? null : _addAllToCart,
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
