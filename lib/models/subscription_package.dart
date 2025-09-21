class SubscriptionPackage {
  final int packageId;
  final int vendorTypeId;
  final String nameEn;
  final String nameAr;
  final String descriptionEn;
  final String descriptionAr;
  final double price;
  final double? price2Weeks;
  final int durationMonths;
  final String featuresEn;
  final String featuresAr;
  final int maxProducts;
  final double commissionRate;
  final bool isActive;
  final bool isPopular;
  final String? createdAt;

  SubscriptionPackage({
    required this.packageId,
    required this.vendorTypeId,
    required this.nameEn,
    required this.nameAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.price,
    this.price2Weeks,
    required this.durationMonths,
    required this.featuresEn,
    required this.featuresAr,
    required this.maxProducts,
    required this.commissionRate,
    required this.isActive,
    required this.isPopular,
    this.createdAt,
  });

  factory SubscriptionPackage.fromJson(Map<String, dynamic> json) {
    try {
      return SubscriptionPackage(
        packageId: int.tryParse(json['package_id']?.toString() ?? '') ?? 0,
        vendorTypeId: int.tryParse(json['vendor_type_id']?.toString() ?? '') ?? 0,
        nameEn: json['name_en'] ?? '',
        nameAr: json['name_ar'] ?? '',
        descriptionEn: json['description_en'] ?? '',
        descriptionAr: json['description_ar'] ?? '',
        price: _parseDouble(json['price']),
        price2Weeks: json['price_2weeks'] != null ? _parseDouble(json['price_2weeks']) : null,
        durationMonths: int.tryParse(json['duration_months']?.toString() ?? '') ?? 0,
        featuresEn: _parseFeatures(json['features_en']),
        featuresAr: _parseFeatures(json['features_ar']),
        maxProducts: int.tryParse(json['max_products']?.toString() ?? '') ?? 0,
        commissionRate: _parseDouble(json['commission_rate']),
        isActive: json['is_active'] == 1 || json['is_active'] == true,
        isPopular: json['is_popular'] == 1 || json['is_popular'] == true,
        createdAt: json['created_at'],
      );
    } catch (e) {
                  rethrow;
    }
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed ?? 0.0;
    }
    return 0.0;
  }

  static String _parseFeatures(dynamic features) {
    if (features == null) return '';
    if (features is String) return features;
    if (features is List) {
      return features.map((f) => f.toString()).join('\n');
    }
    return features.toString();
  }

  Map<String, dynamic> toJson() => {
    'package_id': packageId,
    'vendor_type_id': vendorTypeId,
    'name_en': nameEn,
    'name_ar': nameAr,
    'description_en': descriptionEn,
    'description_ar': descriptionAr,
    'price': price,
    'price_2weeks': price2Weeks,
    'duration_months': durationMonths,
    'features_en': featuresEn,
    'features_ar': featuresAr,
    'max_products': maxProducts,
    'commission_rate': commissionRate,
    'is_active': isActive ? 1 : 0,
    'is_popular': isPopular ? 1 : 0,
    'created_at': createdAt,
  };
} 