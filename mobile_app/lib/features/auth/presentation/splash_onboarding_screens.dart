import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../../core/theme/nexora_typography.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _routeNext();
  }

  Future<void> _routeNext() async {
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    final seenOnboarding = prefs.getBool('seen_onboarding') ?? false;
    final session = SupabaseService.client.auth.currentSession;

    if (!mounted) return;
    if (!seenOnboarding) {
      context.go('/onboarding');
    } else if (session == null) {
      context.go('/home');
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NexoraColors.primaryBackground,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: NexoraColors.cardBackground,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: NexoraColors.primaryAccent, width: 1.8),
                boxShadow: NexoraColors.subtleNeonGlow(),
              ),
              child: const Icon(Icons.bolt_rounded, size: 48, color: NexoraColors.primaryAccent),
            ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 22),
            Text(AppConstants.brandName, style: NexoraTypography.displayLarge())
                .animate()
                .fadeIn(delay: 200.ms),
            const SizedBox(height: 6),
            Text(
              AppConstants.tagline,
              style: NexoraTypography.promoHeading(color: NexoraColors.primaryAccent)
                  .copyWith(fontSize: 13, letterSpacing: 2.2),
            ).animate().fadeIn(delay: 350.ms),
          ],
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    (
      icon: Icons.sports_esports_rounded,
      title: 'PRO-GRADE HARDWARE',
      subtitle: 'Curated RTX rigs, 360Hz OLED monitors, and 8KHz wireless esports gear delivered across India.',
    ),
    (
      icon: Icons.auto_awesome_rounded,
      title: 'AI GEAR RECOMMENDER & SETUP BUILDER',
      subtitle: 'Build complete setups with real-time compatibility and AI recommendations tailored to your budget.',
    ),
    (
      icon: Icons.military_tech_rounded,
      title: 'EARN NEXORA XP & UNLOCK REWARDS',
      subtitle: 'Level up from Rookie to Legend on every order and verified review with exclusive member perks.',
    ),
  ];

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_onboarding', true);
    if (mounted) context.go('/auth/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: _finish, child: const Text('Skip')),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) {
                    final s = _slides[i];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: NexoraColors.cardBackground,
                            shape: BoxShape.circle,
                            border: Border.all(color: NexoraColors.primaryAccent.withValues(alpha: 0.45)),
                            boxShadow: NexoraColors.subtleNeonGlow(),
                          ),
                          child: Icon(s.icon, size: 72, color: NexoraColors.primaryAccent),
                        ),
                        const SizedBox(height: 36),
                        Text(s.title, style: NexoraTypography.headingMedium(), textAlign: TextAlign.center),
                        const SizedBox(height: 14),
                        Text(s.subtitle, style: NexoraTypography.bodyMuted(), textAlign: TextAlign.center),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _page == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _page == i ? NexoraColors.primaryAccent : NexoraColors.border,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: () {
                  if (_page < _slides.length - 1) {
                    _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                  } else {
                    _finish();
                  }
                },
                child: Text(_page == _slides.length - 1 ? 'ENTER THE ARENA' : 'NEXT'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
