import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/services/device_services.dart';
import 'core/services/supabase_service.dart';
import 'core/theme/nexora_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
  await NotificationService.initialize();

  runApp(const ProviderScope(child: NexoraGamingApp()));
}

class NexoraGamingApp extends ConsumerWidget {
  const NexoraGamingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: AppConstants.brandName,
      debugShowCheckedModeBanner: false,
      theme: NexoraTheme.darkTheme,
      routerConfig: router,
    );
  }
}
