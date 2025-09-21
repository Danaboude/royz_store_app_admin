class Coupon {
  final int couponId;
  final String code;
  final double? discountPercentage;
  final double? discountAmount;
  final double? minOrderAmount;
  final int? maxUses;
  final int? usedCount;
  final String? expireAt;
  final bool isActive;
  final String? createdAt;

  Coupon({
    required this.couponId,
    required this.code,
    this.discountPercentage,
    this.discountAmount,
    this.minOrderAmount,
    this.maxUses,
    this.usedCount,
    this.expireAt,
    required this.isActive,
    this.createdAt,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) => Coupon(
    couponId: json['coupon_id'] is int ? json['coupon_id'] : int.tryParse(json['coupon_id'].toString()) ?? 0,
    code: json['code'] ?? '',
    discountPercentage: json['discount_percentage'] != null ? double.tryParse(json['discount_percentage'].toString()) : null,
    discountAmount: json['discount_amount'] != null ? double.tryParse(json['discount_amount'].toString()) : null,
    minOrderAmount: json['min_order_amount'] != null ? double.tryParse(json['min_order_amount'].toString()) : null,
    maxUses: json['max_uses'] != null ? (json['max_uses'] is int ? json['max_uses'] : int.tryParse(json['max_uses'].toString())) : null,
    usedCount: json['used_count'] != null ? (json['used_count'] is int ? json['used_count'] : int.tryParse(json['used_count'].toString())) : null,
    expireAt: json['expire_at'],
    isActive: json['is_active'] == 1 || json['is_active'] == true,
    createdAt: json['created_at'],
  );

  Map<String, dynamic> toJson() => {
    'coupon_id': couponId,
    'code': code,
    'discount_percentage': discountPercentage,
    'discount_amount': discountAmount,
    'min_order_amount': minOrderAmount,
    'max_uses': maxUses,
    'used_count': usedCount,
    'expire_at': expireAt,
    'is_active': isActive ? 1 : 0,
    'created_at': createdAt,
  };
} 