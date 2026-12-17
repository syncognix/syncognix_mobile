class ServiceCategory {
  final String slug;
  final String title;
  final String shortTitle;
  final String description;
  final String imageUrl;
  final int serviceCount;
  final int minPrice;

  const ServiceCategory({
    required this.slug,
    required this.title,
    required this.shortTitle,
    required this.description,
    required this.imageUrl,
    required this.serviceCount,
    required this.minPrice,
  });

  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    return ServiceCategory(
      slug: json['slug'] as String,
      title: json['title'] as String,
      shortTitle: json['shortTitle'] as String,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String? ?? '',
      serviceCount: (json['serviceCount'] as num?)?.toInt() ?? 0,
      minPrice: (json['minPrice'] as num?)?.toInt() ?? 0,
    );
  }
}

class ServicePackage {
  final String? playProductId;
  final String scopeKey;
  final String scopeGuidance;
  final String name;
  final int price;
  final String billing;
  final String description;
  final bool popular;
  final List<String> features;

  const ServicePackage({
    this.playProductId,
    this.scopeKey = '',
    this.scopeGuidance = '',
    required this.name,
    required this.price,
    required this.billing,
    required this.description,
    required this.popular,
    required this.features,
  });

  factory ServicePackage.fromJson(Map<String, dynamic> json) {
    return ServicePackage(
      playProductId: json["playProductId"] as String?,
      scopeKey: json['scopeKey'] as String? ?? '',
      scopeGuidance: json['scopeGuidance'] as String? ?? '',
      name: json['name'] as String? ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      billing: json['billing'] as String? ?? 'one-time',
      description: json['description'] as String? ?? '',
      popular: json['popular'] as bool? ?? false,
      features: (json['features'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  String get formattedPrice {
    if (price <= 0) return 'Custom quote';
    final s = price.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
    return billing == 'one-time' ? '\$$s one-time' : '\$$s$billing';
  }
}

class ServiceFaq {
  final String question;
  final String answer;

  const ServiceFaq({required this.question, required this.answer});

  factory ServiceFaq.fromJson(Map<String, dynamic> json) {
    return ServiceFaq(
      question: json['q'] as String? ?? '',
      answer: json['a'] as String? ?? '',
    );
  }
}

class ServiceItem {
  final String slug;
  final String categorySlug;
  final String title;
  final String description;
  final String problem;
  final String imageUrl;
  final int startingPrice;
  final String startingBilling;
  final List<String> deliverables;
  final List<ServicePackage> packages;
  final List<ServiceFaq> faqs;
  final String url;

  const ServiceItem({
    required this.slug,
    required this.categorySlug,
    required this.title,
    required this.description,
    required this.problem,
    required this.imageUrl,
    required this.startingPrice,
    required this.startingBilling,
    required this.deliverables,
    required this.packages,
    required this.faqs,
    required this.url,
  });

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      slug: json['slug'] as String,
      categorySlug: json['categorySlug'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      problem: json['problem'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      startingPrice: (json['startingPrice'] as num?)?.toInt() ?? 0,
      startingBilling: json['startingBilling'] as String? ?? 'one-time',
      deliverables: (json['deliverables'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      packages: (json['packages'] as List<dynamic>? ?? const [])
          .map((e) => ServicePackage.fromJson(e as Map<String, dynamic>))
          .toList(),
      faqs: (json['faqs'] as List<dynamic>? ?? const [])
          .map((e) => ServiceFaq.fromJson(e as Map<String, dynamic>))
          .toList(),
      url: json['url'] as String? ?? '',
    );
  }

  String get formattedStartingPrice {
    if (startingPrice <= 0) return 'Custom quote';
    final s = startingPrice.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
    return startingBilling == 'one-time'
        ? 'From \$$s'
        : 'From \$$s$startingBilling';
  }
}

class ServicesCatalog {
  final List<ServiceCategory> categories;
  final List<ServiceItem> services;

  const ServicesCatalog({
    required this.categories,
    required this.services,
  });

  List<ServiceItem> servicesByCategory(String categorySlug) =>
      services.where((s) => s.categorySlug == categorySlug).toList();

  ServiceCategory? categoryBySlug(String slug) {
    for (final c in categories) {
      if (c.slug == slug) return c;
    }
    return null;
  }

  ServiceItem? serviceBySlug(String categorySlug, String serviceSlug) {
    for (final s in services) {
      if (s.categorySlug == categorySlug && s.slug == serviceSlug) return s;
    }
    return null;
  }
}
