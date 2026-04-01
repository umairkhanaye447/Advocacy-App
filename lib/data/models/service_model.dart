class ServiceModel {
  final int id;
  final int categoryId;
  final int subCategoryId;
  final String serviceName;
  final String logo;
  final String price;
  final List<String> servicePoints;
  final Category? category;
  final SubCategory? subCategory;

  ServiceModel({
    required this.id,
    required this.categoryId,
    required this.subCategoryId,
    required this.serviceName,
    required this.logo,
    required this.price,
    required this.servicePoints,
    this.category,
    this.subCategory,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] ?? 0,
      categoryId: json['categoryId'] ?? 0,
      subCategoryId: json['subCategoryId'] ?? 0,
      serviceName: json['serviceName'] ?? '',
      logo: json['logo'] ?? '',
      price: json['price'] ?? '',
      servicePoints: List<String>.from(json['servicePoints'] ?? []),
      category:
          json['category'] != null ? Category.fromJson(json['category']) : null,
      subCategory:
          json['subCategory'] != null
              ? SubCategory.fromJson(json['subCategory'])
              : null,
    );
  }
}

class Category {
  final int id;
  final String name;
  final String? description;

  Category({required this.id, required this.name, this.description});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
    );
  }
}

class SubCategory {
  final int id;
  final String name;
  final String? description;

  SubCategory({required this.id, required this.name, this.description});

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
    );
  }
}
