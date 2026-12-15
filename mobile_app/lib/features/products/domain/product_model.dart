class ProductVariant {
  final String id;
  final String variantName;
  final String variantValue;
  final double additionalPrice;
  final int stockQuantity;

  const ProductVariant({
    required this.id,
    required this.variantName,
    required this.variantValue,
    required this.additionalPrice,
    required this.stockQuantity,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) => ProductVariant(
        id: json['id'] as String,
        variantName: json['variant_name'] as String,
        variantValue: json['variant_value'] as String,
        additionalPrice: double.tryParse(json['additional_price'].toString()) ?? 0,
        stockQuantity: (json['stock_quantity'] as num?)?.toInt() ?? 0,
      );
}

class ProductSpecification {
  final String name;
  final String value;

  const ProductSpecification({required this.name, required this.value});

  factory ProductSpecification.fromJson(Map<String, dynamic> json) => ProductSpecification(
        name: json['specification_name'] as String,
        value: json['specification_value'] as String,
      );
}

class ProductReview {
  final String id;
  final String userId;
  final String reviewerName;
  final int rating;
  final String reviewText;
  final List<String> imageUrls;
  final DateTime createdAt;

  const ProductReview({
    required this.id,
    required this.userId,
    required this.reviewerName,
    required this.rating,
    required this.reviewText,
    required this.imageUrls,
    required this.createdAt,
  });

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    final profile = json['profile'] as Map<String, dynamic>?;
    return ProductReview(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      reviewerName: (profile?['full_name'] as String?)?.isNotEmpty == true
          ? profile!['full_name'] as String
          : 'Nexora Gamer',
      rating: (json['rating'] as num).toInt(),
      reviewText: json['review_text'] as String,
      imageUrls: (json['image_urls'] as List<dynamic>?)?.cast<String>() ?? const [],
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class ProductModel {
  final String id;
  final String categoryId;
  final String categoryName;
  final String categorySlug;
  final String brandId;
  final String brandName;
  final String name;
  final String slug;
  final String description;
  final double price;
  final double? originalPrice;
  final String sku;
  final int stockQuantity;
  final double rating;
  final String warranty;
  final bool isFeatured;
  final List<String> images;
  final List<ProductVariant> variants;
  final List<ProductSpecification> specifications;

  const ProductModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.categorySlug,
    required this.brandId,
    required this.brandName,
    required this.name,
    required this.slug,
    required this.description,
    required this.price,
    this.originalPrice,
    required this.sku,
    required this.stockQuantity,
    required this.rating,
    required this.warranty,
    required this.isFeatured,
    required this.images,
    this.variants = const [],
    this.specifications = const [],
  });

  String? get primaryImage => images.isNotEmpty ? images.first : null;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final cat = json['category'] as Map<String, dynamic>?;
    final brand = json['brand'] as Map<String, dynamic>?;
    final rawImages = (json['images'] as List<dynamic>? ?? [])
        .map((e) => e as Map<String, dynamic>)
        .toList()
      ..sort((a, b) => ((a['display_order'] as num?) ?? 0).compareTo((b['display_order'] as num?) ?? 0));

    return ProductModel(
      id: json['id'] as String,
      categoryId: json['category_id'] as String,
      categoryName: cat?['name'] as String? ?? 'Gaming Gear',
      categorySlug: cat?['slug'] as String? ?? '',
      brandId: json['brand_id'] as String,
      brandName: brand?['name'] as String? ?? 'Nexora',
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String,
      price: double.tryParse(json['price'].toString()) ?? 0,
      originalPrice: json['original_price'] != null
          ? double.tryParse(json['original_price'].toString())
          : null,
      sku: json['sku'] as String,
      stockQuantity: (json['stock_quantity'] as num?)?.toInt() ?? 0,
      rating: double.tryParse(json['rating'].toString()) ?? 0,
      warranty: json['warranty'] as String? ?? '1 Year Warranty',
      isFeatured: json['is_featured'] as bool? ?? false,
      images: rawImages.map((e) => e['image_url'] as String).toList(),
      variants: (json['variants'] as List<dynamic>? ?? [])
          .map((e) => ProductVariant.fromJson(e as Map<String, dynamic>))
          .toList(),
      specifications: (json['specifications'] as List<dynamic>? ?? [])
          .map((e) => ProductSpecification.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? imageUrl;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.imageUrl,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as String,
        name: json['name'] as String,
        slug: json['slug'] as String,
        description: json['description'] as String?,
        imageUrl: json['image_url'] as String?,
      );
}
