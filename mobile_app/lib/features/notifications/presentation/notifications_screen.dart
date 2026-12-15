import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/shared_widgets/nexora_state_views.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';
import '../../profile/data/profile_rewards_repository.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifsAsync = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: notifsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => NexoraErrorState(message: '$e'),
        data: (items) => items.isEmpty
            ? const NexoraEmptyState(
                icon: Icons.notifications_none_rounded,
                title: 'All Caught Up',
                subtitle: 'Order alerts, flash sales, price drops & XP rewards appear here.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final n = items[i];
                  final isRead = n['is_read'] as bool? ?? false;
                  return ListTile(
                    tileColor: NexoraColors.cardBackground,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: isRead ? NexoraColors.border : NexoraColors.primaryAccent),
                    ),
                    leading: Icon(
                      Icons.bolt_rounded,
                      color: isRead ? NexoraColors.secondaryText : NexoraColors.primaryAccent,
                    ),
                    title: Text(n['title'] as String, style: NexoraTypography.titleSmall()),
                    subtitle: Text(n['message'] as String, style: NexoraTypography.bodyMuted()),
                    onTap: () async {
                      if (!isRead) {
                        await ref.read(profileRepositoryProvider).markNotificationRead(n['id'] as String);
                        ref.invalidate(notificationsProvider);
                      }
                    },
                  );
                },
              ),
      ),
    );
  }
}
