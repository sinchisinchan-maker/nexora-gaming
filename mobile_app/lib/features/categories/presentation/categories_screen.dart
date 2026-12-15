import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/shared_widgets/nexora_skeleton.dart';
import '../../../core/shared_widgets/nexora_state_views.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';
import '../../products/data/product_repository.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catsAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gaming Arsenal'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () => context.push('/search')),
        ],
      ),
      body: catsAsync.when(
        loading: () => const Padding(padding: EdgeInsets.all(16), child: NexoraProductGridSkeleton()),
        error: (e, _) => NexoraErrorState(message: '$e', onRetry: () => ref.invalidate(categoriesProvider)),
        data: (cats) => LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 680 ? 3 : 2;
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: cats.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (_, i) {
                final c = cats[i];
                return InkWell(
                  onTap: () => context.push('/search?category=${c.slug}'),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: NexoraColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: NexoraColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (c.imageUrl != null)
                          CachedNetworkImage(
                            imageUrl: c.imageUrl!,
                            fit: BoxFit.cover,
                            color: Colors.black.withValues(alpha: 0.48),
                            colorBlendMode: BlendMode.darken,
                          ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(c.name, style: NexoraTypography.titleSmall()),
                              if (c.description != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  c.description!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11.5, color: NexoraColors.secondaryText),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
