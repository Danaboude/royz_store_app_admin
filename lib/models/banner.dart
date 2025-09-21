class BannerModel {
  final int id;
  final String imageUrl;
  final String? link;
  final int? order;
  final bool isActive;
  final String? createdAt;
  final String? updatedAt;

  BannerModel({
    required this.id,
    required this.imageUrl,
    this.link,
    this.order,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) => BannerModel(
    id: json['id'] ?? 0,
    imageUrl: json['image_url'] ?? '',
    link: json['link'],
    order: json['order'],
    isActive: json['is_active'] == 1 || json['is_active'] == true,
    createdAt: json['created_at'],
    updatedAt: json['updated_at'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'image_url': imageUrl,
    'link': link,
    'order': order,
    'is_active': isActive ? 1 : 0,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
} 