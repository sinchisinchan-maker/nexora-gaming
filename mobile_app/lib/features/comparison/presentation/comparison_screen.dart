import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/shared_widgets/nexora_state_views.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../../wishlist/data/wishlist_comparison_providers.dart';

class ComparisonScreen extends ConsumerWidget {
  const ComparisonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(comparisonProvider);

    if (products.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Comparison Arena')),
        body: const NexoraEmptyState(
          icon: Icons.compare_arrows_rounded,
          title: 'Comparison Arena Empty',
          subtitle: 'Tap the compare icon on up to 4 products to benchmark specs, ratings & prices side-by-side.',
        ),
      );
    }

    final lowestPrice = products.map((p) => p.price).reduce((a, b) => a < b ? a : b);
    final highestRating = products.map((p) => p.rating).reduce((a, b) => a > b ? a : b);
    final allSpecKeys = <String>{
      for (final p in products)
        for (final s in p.specifications) s.name,
    }.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Comparison Arena (${products.length}/4)'),
        actions: [
          TextButton(
            onPressed: () => ref.read(comparisonProvider.notifier).clear(),
            child: const Text('Clear'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(NexoraColors.cardBackground),
            dataRowColor: WidgetStateProperty.all(NexoraColors.secondaryBackground),
            border: TableBorder.all(color: NexoraColors.border, borderRadius: BorderRadius.circular(12)),
            columns: [
              const DataColumn(label: Text('Attribute')),
              ...products.map(
                (p) => DataColumn(
                  label: SizedBox(
                    width: 150,
                    child: Row(
                      children: [
                        Expanded(child: Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis)),
                        IconButton(
                          icon: const Icon(Icons.close, size: 16),
                          onPressed: () => ref.read(comparisonProvider.notifier).remove(p.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            rows: [
              DataRow(cells: [
                const DataCell(Text('Brand')),
                ...products.map((p) => DataCell(Text(p.brandName))),
              ]),
              DataRow(cells: [
                const DataCell(Text('Price')),
                ...products.map(
                  (p) => DataCell(
                    Text(
                      CurrencyFormatter.formatInr(p.price),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: p.price == lowestPrice ? NexoraColors.primaryAccent : NexoraColors.primaryText,
                      ),
                    ),
                  ),
                ),
              ]),
              DataRow(cells: [
                const DataCell(Text('Rating')),
                ...products.map(
                  (p) => DataCell(
                    Text(
                      '${p.rating.toStringAsFixed(1)} ★',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: p.rating == highestRating ? NexoraColors.warning : NexoraColors.primaryText,
                      ),
                    ),
                  ),
                ),
              ]),
              DataRow(cells: [
                const DataCell(Text('Warranty')),
                ...products.map((p) => DataCell(Text(p.warranty))),
              ]),
              DataRow(cells: [
                const DataCell(Text('Availability')),
                ...products.map(
                  (p) => DataCell(
                    Text(
                      p.stockQuantity > 0 ? 'In Stock (${p.stockQuantity})' : 'Out of Stock',
                      style: TextStyle(color: p.stockQuantity > 0 ? NexoraColors.success : NexoraColors.error),
                    ),
                  ),
                ),
              ]),
              ...allSpecKeys.map(
                (key) => DataRow(cells: [
                  DataCell(Text(key, style: NexoraTypography.bodyMuted())),
                  ...products.map((p) {
                    final matches = p.specifications.where((s) => s.name == key);
                    final match = matches.isEmpty ? null : matches.first;
                    return DataCell(Text(match?.value ?? '—'));
                  }),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
