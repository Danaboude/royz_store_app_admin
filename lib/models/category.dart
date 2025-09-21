class Category {
  final int category_id;
  final String name_en;
  final String? name_ar;
  final String? description_en;
  final String? description_ar;

  Category({
    required this.category_id,
    required this.name_en,
    this.name_ar,
    this.description_en,
    this.description_ar,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    final id = json['category_id'];
    if (id == null) {
      throw ArgumentError('category_id is required and cannot be null');
    }
    return Category(
      category_id: id is int ? id : int.tryParse(id.toString()) ?? (throw ArgumentError('category_id must be int')),
      name_en: json['name_en'] ?? '',
      name_ar: json['name_ar'],
      description_en: json['description_en'],
      description_ar: json['description_ar'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_id': category_id,
      'name_en': name_en,
      'name_ar': name_ar,
      'description_en': description_en,
      'description_ar': description_ar,
    };
  }
}
