import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/shared_widgets/nexora_button.dart';
import '../../../core/shared_widgets/nexora_state_views.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../../gaming_setup/data/gaming_ecosystem_repository.dart';
import '../../products/data/product_repository.dart';

class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  void _openUploadSheet(BuildContext context, WidgetRef ref) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    File? pickedFile;
    final selectedProductIds = <String>{};
    final allProducts = ref.read(allProductsProvider).valueOrNull ?? [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: NexoraColors.cardBackground,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Share Your Gaming Setup', style: NexoraTypography.headingMedium()),
                const SizedBox(height: 12),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Setup Title')),
                const SizedBox(height: 10),
                TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Describe your rig & peripherals')),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final img = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 82);
                    if (img != null) setModalState(() => pickedFile = File(img.path));
                  },
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(pickedFile == null ? 'Upload Setup Photo' : 'Photo Selected ✓'),
                ),
                const SizedBox(height: 10),
                Text('Tag Used Gear', style: NexoraTypography.titleSmall()),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: allProducts.take(6).map((p) {
                    final sel = selectedProductIds.contains(p.id);
                    return FilterChip(
                      label: Text(p.name, style: const TextStyle(fontSize: 11)),
                      selected: sel,
                      onSelected: (v) => setModalState(() => v ? selectedProductIds.add(p.id) : selectedProductIds.remove(p.id)),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                NexoraButton(
                  label: 'PUBLISH SETUP',
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    final tagged = allProducts.where((p) => selectedProductIds.contains(p.id)).toList();
                    await ref.read(gamingEcosystemRepoProvider).saveGamingSetup(
                          title: titleCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                          visibility: 'public',
                          products: tagged,
                          imageFile: pickedFile,
                        );
                    ref.invalidate(communitySetupsProvider);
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
  Widget build(BuildContext context, WidgetRef ref) {
    final setupsAsync = ref.watch(communitySetupsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Setup Community')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openUploadSheet(context, ref),
        backgroundColor: NexoraColors.primaryAccent,
        foregroundColor: NexoraColors.primaryBackground,
        icon: const Icon(Icons.add_a_photo_rounded),
        label: const Text('Post Setup'),
      ),
      body: setupsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => NexoraErrorState(message: '$e'),
        data: (setups) => setups.isEmpty
            ? const NexoraEmptyState(
                icon: Icons.photo_library_outlined,
                title: 'No Community Setups Yet',
                subtitle: 'Be the first gamer to showcase your battlestation!',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: setups.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (_, i) {
                  final setup = setups[i];
                  return Container(
                    decoration: BoxDecoration(
                      color: NexoraColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: NexoraColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (setup.imageUrl != null)
                          CachedNetworkImage(imageUrl: setup.imageUrl!, height: 190, width: double.infinity, fit: BoxFit.cover),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(child: Text(setup.title, style: NexoraTypography.titleSmall())),
                                  Text(CurrencyFormatter.formatInr(setup.totalPrice), style: const TextStyle(color: NexoraColors.primaryAccent, fontWeight: FontWeight.w700)),
                                ],
                              ),
                              Text('by ${setup.ownerName}', style: NexoraTypography.bodyMuted()),
                              if (setup.description != null && setup.description!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(setup.description!, style: NexoraTypography.bodyMedium()),
                              ],
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  TextButton.icon(
                                    onPressed: () => Share.share('Check out "${setup.title}" on NEXORA GAMING!'),
                                    icon: const Icon(Icons.share, size: 16),
                                    label: const Text('Share'),
                                  ),
                                  TextButton.icon(
                                    onPressed: () async {
                                      await ref.read(gamingEcosystemRepoProvider).reportSetup(
                                            setupId: setup.id,
                                            reason: 'Inappropriate or off-topic content',
                                          );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Setup reported for moderation review')),
                                        );
                                      }
                                    },
                                    icon: const Icon(Icons.flag_outlined, size: 16),
                                    label: const Text('Report'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
