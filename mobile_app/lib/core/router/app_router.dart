import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/ai_recommender/presentation/ai_recommender_screen.dart';
import '../../features/auth/presentation/auth_screens.dart';
import '../../features/auth/presentation/splash_onboarding_screens.dart';
import '../../features/cart/presentation/cart_screen.dart';
import '../../features/categories/presentation/categories_screen.dart';
import '../../features/checkout/presentation/checkout_screen.dart';
import '../../features/community/presentation/community_screen.dart';
import '../../features/comparison/presentation/comparison_screen.dart';
import '../../features/deals/presentation/deals_screen.dart';
import '../../features/gaming_setup/presentation/setup_builder_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/home/presentation/main_shell.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/orders/presentation/orders_screens.dart';
import '../../features/products/presentation/product_detail_screen.dart';
import '../../features/profile/presentation/profile_support_screens.dart';
import '../../features/rewards/presentation/rewards_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/wishlist/presentation/wishlist_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/auth/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/auth/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(
        path: '/auth/otp',
        builder: (_, state) => OtpVerificationScreen(initialEmail: state.extra as String?),
      ),
      GoRoute(path: '/auth/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),

      ShellRoute(
        builder: (_, state, child) {
          final loc = state.matchedLocation;
          int idx = 0;
          if (loc.startsWith('/categories')) idx = 1;
          if (loc.startsWith('/setup-builder')) idx = 2;
          if (loc.startsWith('/cart')) idx = 3;
          if (loc.startsWith('/profile')) idx = 4;
          return MainShell(currentIndex: idx, child: child);
        },
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/categories', builder: (_, __) => const CategoriesScreen()),
          GoRoute(path: '/setup-builder', builder: (_, __) => const SetupBuilderScreen()),
          GoRoute(path: '/cart', builder: (_, __) => const CartScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),

      GoRoute(
        path: '/search',
        builder: (_, state) => SearchScreen(initialCategory: state.uri.queryParameters['category']),
      ),
      GoRoute(path: '/scanner', builder: (_, __) => const BarcodeScannerScreen()),
      GoRoute(
        path: '/product/:id',
        builder: (_, state) => ProductDetailScreen(productId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/checkout', builder: (_, __) => const CheckoutScreen()),
      GoRoute(
        path: '/order-confirmation',
        builder: (_, state) => OrderConfirmationScreen(orderNumber: (state.extra as String?) ?? 'NXG'),
      ),
      GoRoute(path: '/orders', builder: (_, __) => const OrdersScreen()),
      GoRoute(path: '/wishlist', builder: (_, __) => const WishlistScreen()),
      GoRoute(path: '/compare', builder: (_, __) => const ComparisonScreen()),
      GoRoute(path: '/ai-recommender', builder: (_, __) => const AiRecommenderScreen()),
      GoRoute(path: '/rewards', builder: (_, __) => const RewardsScreen()),
      GoRoute(path: '/deals', builder: (_, __) => const DealsScreen()),
      GoRoute(path: '/community', builder: (_, __) => const CommunityScreen()),
      GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
      GoRoute(path: '/support', builder: (_, __) => const SupportScreen()),
    ],
  );
});
