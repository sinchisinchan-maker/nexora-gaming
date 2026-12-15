import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/shared_widgets/nexora_button.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../../cart/data/cart_provider.dart';
import '../../gaming_setup/data/gaming_ecosystem_repository.dart';
import '../../products/data/product_repository.dart';

class AiRecommenderScreen extends ConsumerStatefulWidget {
  const AiRecommenderScreen({super.key});

  @override
  ConsumerState<AiRecommenderScreen> createState() => _AiRecommenderScreenState();
}

class _AiRecommenderScreenState extends ConsumerState<AiRecommenderScreen> {
  final _budgetCtrl = TextEditingController(text: '50000');
  final _gamesCtrl = TextEditingController(text: 'Valorant, CS2, Apex Legends');
  String _platform = 'PC Desktop / Laptop';
  String _performance = 'Competitive 144Hz+';
  final Set<String> _equipment = {'mouse', 'keyboard', 'headset', 'monitor'};
  bool _loading = false;
  Map<String, dynamic>? _result;

  Future<void> _generate() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(gamingEcosystemRepoProvider).recommendGear(
            budget: double.tryParse(_budgetCtrl.text) ?? 50000,
            games: _gamesCtrl.text.trim(),
            platform: _platform,
            equipment: _equipment.toList(),
            performance: _performance,
          );
      if (!mounted) return;
      setState(() => _result = res);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final recs = (_result?['recommendations'] as List<dynamic>?) ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('AI Gaming Gear Recommender')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: NexoraColors.cardBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: NexoraColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('1. What is your budget? (INR ₹)', style: NexoraTypography.titleSmall()),
                const SizedBox(height: 8),
                TextField(
                  controller: _budgetCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(prefixText: '₹ '),
                ),
                const SizedBox(height: 14),
                Text('2. Which games do you play?', style: NexoraTypography.titleSmall()),
                const SizedBox(height: 8),
                TextField(controller: _gamesCtrl),
                const SizedBox(height: 14),
                Text('3. Which platform do you use?', style: NexoraTypography.titleSmall()),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _platform,
                  dropdownColor: NexoraColors.cardBackground,
                  items: const [
                    DropdownMenuItem(value: 'PC Desktop / Laptop', child: Text('PC Desktop / Laptop')),
                    DropdownMenuItem(value: 'Gaming Laptop', child: Text('Gaming Laptop')),
                    DropdownMenuItem(value: 'Console / Hybrid', child: Text('Console / Hybrid')),
                  ],
                  onChanged: (v) => setState(() => _platform = v!),
                ),
                const SizedBox(height: 14),
                Text('4. Equipment needed', style: NexoraTypography.titleSmall()),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['laptop', 'desktop', 'monitor', 'keyboard', 'mouse', 'headset', 'chair']
                      .map((eq) => FilterChip(
                            label: Text(eq.toUpperCase()),
                            selected: _equipment.contains(eq),
                            onSelected: (sel) => setState(() => sel ? _equipment.add(eq) : _equipment.remove(eq)),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 14),
                Text('5. Expected performance level', style: NexoraTypography.titleSmall()),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _performance,
                  dropdownColor: NexoraColors.cardBackground,
                  items: const [
                    DropdownMenuItem(value: 'Budget Esports', child: Text('Budget Esports')),
                    DropdownMenuItem(value: 'Competitive 144Hz+', child: Text('Competitive 144Hz+')),
                    DropdownMenuItem(value: 'Pro 240Hz-360Hz / 4K', child: Text('Pro 240Hz-360Hz / 4K')),
                  ],
                  onChanged: (v) => setState(() => _performance = v!),
                ),
                const SizedBox(height: 18),
                NexoraButton(
                  label: 'GENERATE AI LOADOUT',
                  icon: Icons.auto_awesome_rounded,
                  isLoading: _loading,
                  onPressed: _generate,
                ),
              ],
            ),
          ),

          if (_result != null) ...[
            const SizedBox(height: 20),
            Text(_result!['summary'] as String? ?? '', style: NexoraTypography.titleSmall()),
            const SizedBox(height: 6),
            Text(
              'Estimated Total: ${CurrencyFormatter.formatInr((_result!['total_price'] as num?) ?? 0)}',
              style: NexoraTypography.headingMedium(color: NexoraColors.primaryAccent),
            ),
            const SizedBox(height: 12),
            ...recs.map((item) {
              final map = item as Map<String, dynamic>;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: NexoraColors.cardBackground,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: NexoraColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(map['name'] as String, style: NexoraTypography.titleSmall())),
                        Text(CurrencyFormatter.formatInr((map['price'] as num)), style: const TextStyle(color: NexoraColors.primaryAccent, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(map['reason'] as String? ?? '', style: NexoraTypography.bodyMuted()),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        OutlinedButton(
                          onPressed: () => context.push('/product/${map['product_id']}'),
                          child: const Text('Inspect'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () async {
                            final prod = await ref.read(productRepositoryProvider).fetchProductById(map['product_id'] as String);
                            if (prod != null) {
                              await ref.read(cartProvider.notifier).addItem(prod);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('${prod.name} added to cart')),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(minimumSize: const Size(120, 40)),
                          child: const Text('Add to Cart'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
