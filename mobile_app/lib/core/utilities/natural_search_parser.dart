class ParsedSearchQuery {
  final String keywords;
  final double? maxPrice;
  final double? minPrice;
  final String? categoryHint;

  const ParsedSearchQuery({
    required this.keywords,
    this.maxPrice,
    this.minPrice,
    this.categoryHint,
  });
}

class NaturalSearchParser {
  NaturalSearchParser._();

  /// Parses queries like "Gaming mouse under ₹2000" or "laptop above 80000"
  static ParsedSearchQuery parse(String rawQuery) {
    var cleaned = rawQuery.trim();
    double? maxPrice;
    double? minPrice;

    final underRegex = RegExp(
      r'(?:under|below|less\s+than|<)\s*[₹rs\.\s]*([\d,]+)',
      caseSensitive: false,
    );
    final underMatch = underRegex.firstMatch(cleaned);
    if (underMatch != null) {
      maxPrice = double.tryParse(underMatch.group(1)!.replaceAll(',', ''));
      cleaned = cleaned.replaceFirst(underMatch.group(0)!, '');
    }

    final aboveRegex = RegExp(
      r'(?:above|over|more\s+than|>)\s*[₹rs\.\s]*([\d,]+)',
      caseSensitive: false,
    );
    final aboveMatch = aboveRegex.firstMatch(cleaned);
    if (aboveMatch != null) {
      minPrice = double.tryParse(aboveMatch.group(1)!.replaceAll(',', ''));
      cleaned = cleaned.replaceFirst(aboveMatch.group(0)!, '');
    }

    const categoryMap = {
      'mouse': 'gaming-mice',
      'mice': 'gaming-mice',
      'keyboard': 'gaming-keyboards',
      'laptop': 'gaming-laptops',
      'desktop': 'gaming-desktops',
      'monitor': 'gaming-monitors',
      'headset': 'gaming-headsets',
      'controller': 'gaming-controllers',
      'chair': 'gaming-chairs',
      'desk': 'gaming-accessories',
      'mousepad': 'gaming-accessories',
    };

    String? categoryHint;
    final lower = cleaned.toLowerCase();
    for (final entry in categoryMap.entries) {
      if (lower.contains(entry.key)) {
        categoryHint = entry.value;
        break;
      }
    }

    final normalizedKeywords = cleaned
        .replaceAll(RegExp(r'\bgaming\b', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return ParsedSearchQuery(
      keywords: normalizedKeywords.isEmpty ? cleaned.trim() : normalizedKeywords,
      maxPrice: maxPrice,
      minPrice: minPrice,
      categoryHint: categoryHint,
    );
  }
}
