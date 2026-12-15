import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';
import '../../profile/data/profile_rewards_repository.dart';

class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final historyAsync = ref.watch(loyaltyHistoryProvider);
    final achievementsAsync = ref.watch(achievementsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Gamer XP & Rewards')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          profileAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('$e'),
            data: (profile) {
              final xp = profile?.xpPoints ?? 0;
              final level = profile?.gamerLevel ?? 'Rookie';
              final nextCap = xp < 1200 ? 1200 : (xp < 4000 ? 4000 : 10000);
              final progress = (xp / nextCap).clamp(0.0, 1.0);

              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF171D25), Color(0xFF23163D)]),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: NexoraColors.secondaryAccent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(level.toUpperCase(), style: NexoraTypography.promoHeading(color: NexoraColors.primaryAccent)),
                    const SizedBox(height: 6),
                    Text('$xp XP', style: NexoraTypography.displayLarge()),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: NexoraColors.border,
                      color: NexoraColors.primaryAccent,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(height: 8),
                    Text('Next tier threshold: $nextCap XP • Tiers: Rookie → Pro Gamer → Elite Gamer → Legend', style: NexoraTypography.bodyMuted()),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Text('Unlocked Achievements', style: NexoraTypography.titleSmall()),
          const SizedBox(height: 8),
          achievementsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (badges) => badges.isEmpty
                ? Text('Earn 100+ XP via verified purchases or reviews to unlock badges.', style: NexoraTypography.bodyMuted())
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: badges
                        .map((b) => Chip(
                              avatar: const Icon(Icons.military_tech, color: NexoraColors.primaryAccent, size: 18),
                              label: Text(b['achievement_name'] as String),
                            ))
                        .toList(),
                  ),
          ),
          const SizedBox(height: 20),
          Text('XP Reward History', style: NexoraTypography.titleSmall()),
          const SizedBox(height: 8),
          historyAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('$e'),
            data: (rows) => rows.isEmpty
                ? Text('No XP transactions recorded yet.', style: NexoraTypography.bodyMuted())
                : Column(
                    children: rows
                        .map((r) => ListTile(
                              tileColor: NexoraColors.cardBackground,
                              title: Text(r['description'] as String),
                              subtitle: Text((r['transaction_type'] as String).toUpperCase()),
                              trailing: Text('+${r['xp_amount']} XP', style: const TextStyle(color: NexoraColors.primaryAccent, fontWeight: FontWeight.w700)),
                            ))
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}
