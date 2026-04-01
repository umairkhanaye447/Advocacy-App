class SubscriptionModel {
  final int id;
  final String planName;
  final String tier;
  final String level;
  final String monthlyPriceBHD;
  final String monthlyPriceUSD;
  final bool isPopular;
  final bool isActive;
  final List<String> support24_7;
  final List<Category> categories;

  SubscriptionModel({
    required this.id,
    required this.planName,
    required this.tier,
    required this.level,
    required this.monthlyPriceBHD,
    required this.monthlyPriceUSD,
    required this.isPopular,
    required this.isActive,
    required this.support24_7,
    required this.categories,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id'] ?? 0,
      planName: json['planName'] ?? '',
      tier: json['tier'] ?? '',
      level: json['level'] ?? '',
      monthlyPriceBHD: json['monthlyPriceBHD'] ?? '0.00',
      monthlyPriceUSD: json['monthlyPriceUSD'] ?? '0.00',
      isPopular: json['isPopular'] ?? false,
      isActive: json['isActive'] ?? false,
      support24_7: List<String>.from(json['support24_7'] ?? []),
      categories:
          (json['categories'] as List<dynamic>?)
              ?.map((category) => Category.fromJson(category))
              .toList() ??
          [],
    );
  }
}

class Category {
  final int categoryId;
  final String categoryName;
  final List<Service> services;

  Category({
    required this.categoryId,
    required this.categoryName,
    required this.services,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: json['categoryId'] ?? 0,
      categoryName: json['categoryName'] ?? '',
      services:
          (json['services'] as List<dynamic>?)
              ?.map((service) => Service.fromJson(service))
              .toList() ??
          [],
    );
  }
}

class Service {
  final int serviceId;
  final String serviceName;
  final int maxServiceLimit;

  Service({
    required this.serviceId,
    required this.serviceName,
    required this.maxServiceLimit,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      serviceId: json['serviceId'] ?? 0,
      serviceName: json['serviceName'] ?? '',
      maxServiceLimit: json['maxServiceLimit'] ?? 0,
    );
  }
}
