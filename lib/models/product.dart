class Product {
  final int productId;
  final int vendorId;
  final int categoryId;
  final String name;
  final String? description;
  final double price;
  final int stock;
  final String? imageUrl;
  final bool isNew;
  final bool isBestSelling;
  final bool isDealOffer;
  final double? originalPrice;
  final double? discountPercentage;
  final String? discountStartDate;
  final String? discountEndDate;
  final bool isGift;
  final String? createdAt;
  final bool deleted;
  final String? categoryNameEn;
  final String? categoryNameAr;
  final String? vendorName;
  final double? averageRating;
  final int? reviewCount;
  final double? finalPrice;
  final bool hasActiveDiscount;

  Product({
    required this.productId,
    required this.vendorId,
    required this.categoryId,
    required this.name,
    this.description,
    required this.price,
    required this.stock,
    this.imageUrl,
    required this.isNew,
    required this.isBestSelling,
    required this.isDealOffer,
    this.originalPrice,
    this.discountPercentage,
    this.discountStartDate,
    this.discountEndDate,
    required this.isGift,
    this.createdAt,
    required this.deleted,
    this.categoryNameEn,
    this.categoryNameAr,
    this.vendorName,
    this.averageRating,
    this.reviewCount,
    this.finalPrice,
    required this.hasActiveDiscount,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      productId: json['product_id'] ?? 0,
      vendorId: json['vendor_id'] ?? 0,
      categoryId: json['category_id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      price: (json['price'] is int)
          ? (json['price'] as int).toDouble()
          : (json['price'] is double)
              ? json['price']
              : double.tryParse(json['price']?.toString() ?? '') ?? 0.0,
      stock: json['stock'] is int
          ? json['stock']
          : int.tryParse(json['stock']?.toString() ?? '') ?? 0,
      imageUrl: json['image_url'],
      isNew: json['is_new'] == 1 || json['is_new'] == true,
      isBestSelling: json['is_best_selling'] == 1 || json['is_best_selling'] == true,
      isDealOffer: json['is_deal_offer'] == 1 || json['is_deal_offer'] == true,
      originalPrice: json['original_price'] != null ? double.tryParse(json['original_price'].toString()) : null,
      discountPercentage: json['discount_percentage'] != null ? double.tryParse(json['discount_percentage'].toString()) : null,
      discountStartDate: json['discount_start_date'],
      discountEndDate: json['discount_end_date'],
      isGift: json['is_gift'] == 1 || json['is_gift'] == true,
      createdAt: json['created_at'],
      deleted: json['deleted'] == 1 || json['deleted'] == true,
      categoryNameEn: json['category_name_en'],
      categoryNameAr: json['category_name_ar'],
      vendorName: json['vendor_name'],
      averageRating: json['average_rating'] != null ? double.tryParse(json['average_rating'].toString()) : null,
      reviewCount: json['review_count'] != null ? int.tryParse(json['review_count'].toString()) : null,
      finalPrice: json['final_price'] != null ? double.tryParse(json['final_price'].toString()) : null,
      hasActiveDiscount: json['has_active_discount'] == 1 || json['has_active_discount'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'vendor_id': vendorId,
      'category_id': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'image_url': imageUrl,
      'is_new': isNew ? 1 : 0,
      'is_best_selling': isBestSelling ? 1 : 0,
      'is_deal_offer': isDealOffer ? 1 : 0,
      'original_price': originalPrice,
      'discount_percentage': discountPercentage,
      'discount_start_date': discountStartDate,
      'discount_end_date': discountEndDate,
      'is_gift': isGift ? 1 : 0,
      'created_at': createdAt,
      'deleted': deleted ? 1 : 0,
      'category_name_en': categoryNameEn,
      'category_name_ar': categoryNameAr,
      'vendor_name': vendorName,
      'average_rating': averageRating,
      'review_count': reviewCount,
      'final_price': finalPrice,
      'has_active_discount': hasActiveDiscount ? 1 : 0,
    };
  }
}
