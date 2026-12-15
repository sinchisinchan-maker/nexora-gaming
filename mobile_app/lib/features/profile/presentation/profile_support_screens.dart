import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/shared_widgets/nexora_button.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';
import '../data/profile_rewards_repository.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final profileAsync = ref.watch(userProfileProvider);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Gamer Profile')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.person_outline_rounded, size: 64, color: NexoraColors.primaryAccent),
                const SizedBox(height: 16),
                Text('Sign in to access orders, setups & Nexora XP', style: NexoraTypography.titleSmall(), textAlign: TextAlign.center),
                const SizedBox(height: 18),
                NexoraButton(label: 'SIGN IN / REGISTER', onPressed: () => context.go('/auth/login')),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Gamer Command Center')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          profileAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('$e'),
            data: (p) => Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: NexoraColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: NexoraColors.border),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () async {
                      final img = await ImagePicker().pickImage(source: ImageSource.gallery);
                      if (img != null) {
                        await ref.read(profileRepositoryProvider).uploadAvatar(File(img.path));
                        ref.invalidate(userProfileProvider);
                      }
                    },
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: NexoraColors.secondaryAccent,
                      backgroundImage: p?.avatarUrl != null ? NetworkImage(p!.avatarUrl!) : null,
                      child: p?.avatarUrl == null ? const Icon(Icons.person, color: Colors.white) : null,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p?.fullName.isNotEmpty == true ? p!.fullName : 'Nexora Gamer', style: NexoraTypography.titleSmall()),
                        Text(p?.email ?? user.email ?? '', style: NexoraTypography.bodyMuted()),
                        const SizedBox(height: 4),
                        Text('${p?.gamerLevel ?? 'Rookie'} • ${p?.xpPoints ?? 0} XP', style: const TextStyle(color: NexoraColors.primaryAccent, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _ProfileTile(icon: Icons.inventory_2_outlined, title: 'My Orders & Tracking', onTap: () => context.push('/orders')),
          _ProfileTile(icon: Icons.favorite_border, title: 'Wishlist & Price Alerts', onTap: () => context.push('/wishlist')),
          _ProfileTile(icon: Icons.military_tech_outlined, title: 'XP Dashboard & Achievements', onTap: () => context.push('/rewards')),
          _ProfileTile(icon: Icons.desktop_windows_outlined, title: 'Gaming Setups Community', onTap: () => context.push('/community')),
          _ProfileTile(icon: Icons.compare_arrows_rounded, title: 'Comparison Arena', onTap: () => context.push('/compare')),
          _ProfileTile(icon: Icons.support_agent_rounded, title: 'Support Tickets & Returns', onTap: () => context.push('/support')),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async {
              await SupabaseService.client.auth.signOut();
              if (context.mounted) context.go('/auth/login');
            },
            icon: const Icon(Icons.logout_rounded, color: NexoraColors.error),
            label: const Text('Logout', style: TextStyle(color: NexoraColors.error)),
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _ProfileTile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: NexoraColors.primaryAccent),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  final _subjectCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _submitting = false;

  Future<void> _submitTicket() async {
    if (_subjectCtrl.text.trim().isEmpty || _descCtrl.text.trim().isEmpty) return;
    setState(() => _submitting = true);
    try {
      await ref.read(profileRepositoryProvider).createSupportTicket(
            subject: _subjectCtrl.text.trim(),
            description: _descCtrl.text.trim(),
          );
      _subjectCtrl.clear();
      _descCtrl.clear();
      ref.invalidate(supportTicketsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Support ticket submitted!')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticketsAsync = ref.watch(supportTicketsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Support Center')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Open a Support Ticket', style: NexoraTypography.titleSmall()),
          const SizedBox(height: 10),
          TextField(controller: _subjectCtrl, decoration: const InputDecoration(labelText: 'Subject')),
          const SizedBox(height: 10),
          TextField(controller: _descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Describe your issue')),
          const SizedBox(height: 14),
          NexoraButton(label: 'SUBMIT TICKET', isLoading: _submitting, onPressed: _submitTicket),
          const SizedBox(height: 24),
          Text('Your Tickets', style: NexoraTypography.titleSmall()),
          const SizedBox(height: 10),
          ticketsAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('$e'),
            data: (tickets) => Column(
              children: tickets
                  .map((t) => ListTile(
                        tileColor: NexoraColors.cardBackground,
                        title: Text(t['subject'] as String),
                        subtitle: Text(t['description'] as String, maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: Chip(label: Text((t['status'] as String).toUpperCase(), style: const TextStyle(fontSize: 11))),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
