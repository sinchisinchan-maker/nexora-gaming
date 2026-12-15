import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/nexora_colors.dart';
import '../../cart/data/cart_provider.dart';
import '../../wishlist/data/wishlist_comparison_providers.dart';

class MainShell extends ConsumerWidget {
  final Widget child;
  final int currentIndex;

  const MainShell({
    super.key,
    required this.child,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(cartProvider).itemCount;
    final compareCount = ref.watch(comparisonProvider).length;

    return Scaffold(
      body: child,
      floatingActionButton: compareCount > 0
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/compare'),
              backgroundColor: NexoraColors.secondaryAccent,
              foregroundColor: NexoraColors.primaryText,
              icon: const Icon(Icons.compare_arrows_rounded),
              label: Text('Compare ($compareCount)'),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: NexoraColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (idx) {
            switch (idx) {
              case 0:
                context.go('/home');
                break;
              case 1:
                context.go('/categories');
                break;
              case 2:
                context.go('/setup-builder');
                break;
              case 3:
                context.go('/cart');
                break;
              case 4:
                context.go('/profile');
                break;
            }
          },
          items: [
            const BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
            const BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Gear'),
            const BottomNavigationBarItem(icon: Icon(Icons.build_rounded), label: 'Builder'),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: cartCount > 0,
                label: Text('$cartCount'),
                child: const Icon(Icons.shopping_cart_rounded),
              ),
              label: 'Cart',
            ),
            const BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
