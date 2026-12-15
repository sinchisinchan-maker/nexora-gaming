import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nexora_gaming_app/core/shared_widgets/nexora_product_card.dart';
import 'package:nexora_gaming_app/core/theme/nexora_theme.dart';
import 'package:nexora_gaming_app/core/utilities/currency_formatter.dart';
import 'package:nexora_gaming_app/core/utilities/natural_search_parser.dart';
import 'package:nexora_gaming_app/core/validators/form_validators.dart';
import 'package:nexora_gaming_app/features/products/domain/product_model.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('NaturalSearchParser', () {
    test('parses natural language price & category query', () {
      final parsed = NaturalSearchParser.parse('Gaming mouse under ₹2000');
      expect(parsed.maxPrice, 2000);
      expect(parsed.categoryHint, 'gaming-mice');
      expect(parsed.keywords.toLowerCase(), contains('mouse'));
    });

    test('parses above price query', () {
      final parsed = NaturalSearchParser.parse('laptop above 80,000');
      expect(parsed.minPrice, 80000);
      expect(parsed.categoryHint, 'gaming-laptops');
    });
  });

  group('CurrencyFormatter & Validators', () {
    test('formats INR and computes discount percentage', () {
      expect(CurrencyFormatter.formatInr(19990), contains('19,990'));
      expect(CurrencyFormatter.discountPercent(1500, 2000), 25);
    });

    test('validates email, password, and 6-digit PIN', () {
      expect(FormValidators.email('player@nexora.gg'), isNull);
      expect(FormValidators.email('bad-email'), isNotNull);
      expect(FormValidators.password('12345678'), isNull);
      expect(FormValidators.postalCode('560001'), isNull);
      expect(FormValidators.postalCode('123'), isNotNull);
    });
  });

  testWidgets('NexoraProductCard renders product name, price, and discount badge', (tester) async {
    const product = ProductModel(
      id: '1',
      categoryId: 'c1',
      categoryName: 'Gaming Mice',
      categorySlug: 'gaming-mice',
      brandId: 'b1',
      brandName: 'Razer',
      name: 'Razer DeathAdder Essential',
      slug: 'razer-deathadder-essential',
      description: '6400 DPI optical mouse',
      price: 1499,
      originalPrice: 2499,
      sku: 'NXG-MOU-002',
      stockQuantity: 10,
      rating: 4.6,
      warranty: '2 Years',
      isFeatured: true,
      images: [],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: NexoraTheme.darkTheme,
        home: Scaffold(
          body: SizedBox(
            width: 220,
            height: 340,
            child: NexoraProductCard(product: product, onTap: () {}),
          ),
        ),
      ),
    );

    expect(find.text('Razer DeathAdder Essential'), findsOneWidget);
    expect(find.text('-40%'), findsOneWidget);
    expect(find.text('RAZER'), findsOneWidget);
  });
}
