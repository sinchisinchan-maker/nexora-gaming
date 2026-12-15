import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/supabase_service.dart';

class UserProfile {
  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String role;
  final String gamerLevel;
  final int xpPoints;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.avatarUrl,
    required this.role,
    required this.gamerLevel,
    required this.xpPoints,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as String,
        fullName: json['full_name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String?,
        avatarUrl: json['avatar_url'] as String?,
        role: json['role'] as String? ?? 'customer',
        gamerLevel: json['gamer_level'] as String? ?? 'Rookie',
        xpPoints: (json['xp_points'] as num?)?.toInt() ?? 0,
      );
}

class ProfileRewardsRepository {
  final SupabaseClient _client;
  ProfileRewardsRepository(this._client);

  Future<UserProfile?> fetchProfile() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    final res = await _client.from('profiles').select().eq('id', userId).maybeSingle();
    return res != null ? UserProfile.fromJson(res) : null;
  }

  Future<void> updateProfile({required String fullName, String? phone}) async {
    final userId = _client.auth.currentUser!.id;
    await _client.from('profiles').update({
      'full_name': fullName,
      'phone': phone,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', userId);
  }

  Future<String> uploadAvatar(File file) async {
    final userId = _client.auth.currentUser!.id;
    final path = '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _client.storage.from('user_avatars').upload(path, file);
    final url = _client.storage.from('user_avatars').getPublicUrl(path);
    await _client.from('profiles').update({'avatar_url': url}).eq('id', userId);
    return url;
  }

  Future<List<Map<String, dynamic>>> fetchLoyaltyTransactions() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    final res = await _client
        .from('loyalty_transactions')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (res as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> fetchAchievements() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    final res = await _client
        .from('gamer_achievements')
        .select()
        .eq('user_id', userId)
        .order('unlocked_at', ascending: false);
    return (res as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> fetchNotifications() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    final res = await _client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (res as List).cast<Map<String, dynamic>>();
  }

  Future<void> markNotificationRead(String id) async {
    await _client.from('notifications').update({'is_read': true}).eq('id', id);
  }

  Future<List<Map<String, dynamic>>> fetchSupportTickets() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    final res = await _client
        .from('support_tickets')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (res as List).cast<Map<String, dynamic>>();
  }

  Future<void> createSupportTicket({required String subject, required String description}) async {
    final userId = _client.auth.currentUser!.id;
    await _client.from('support_tickets').insert({
      'user_id': userId,
      'subject': subject,
      'description': description,
    });
  }
}

final profileRepositoryProvider = Provider<ProfileRewardsRepository>((ref) {
  return ProfileRewardsRepository(ref.watch(supabaseClientProvider));
});

final userProfileProvider = FutureProvider<UserProfile?>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(profileRepositoryProvider).fetchProfile();
});

final loyaltyHistoryProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(profileRepositoryProvider).fetchLoyaltyTransactions();
});

final achievementsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(profileRepositoryProvider).fetchAchievements();
});

final notificationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(profileRepositoryProvider).fetchNotifications();
});

final supportTicketsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(profileRepositoryProvider).fetchSupportTickets();
});
