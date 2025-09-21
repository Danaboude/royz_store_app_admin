class Review {
  final int reviewId;
  final int productId;
  final int customerId;
  final double rating;
  final String comment;
  final String createdAt;
  final String? updatedAt;
  final String? productName;
  final String? customerName;

  Review({
    required this.reviewId,
    required this.productId,
    required this.customerId,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.updatedAt,
    this.productName,
    this.customerName,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    reviewId: json['review_id'] ?? 0,
    productId: json['product_id'] ?? 0,
    customerId: json['customer_id'] ?? 0,
    rating: (json['rating'] is int)
      ? (json['rating'] as int).toDouble()
      : (json['rating'] is double)
        ? json['rating']
        : double.tryParse(json['rating']?.toString() ?? '') ?? 0.0,
    comment: json['comment'] ?? '',
    createdAt: json['created_at'] ?? '',
    updatedAt: json['updated_at'],
    productName: json['product_name'],
    customerName: json['customer_name'],
  );

  Map<String, dynamic> toJson() => {
    'review_id': reviewId,
    'product_id': productId,
    'customer_id': customerId,
    'rating': rating,
    'comment': comment,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'product_name': productName,
    'customer_name': customerName,
  };
} 