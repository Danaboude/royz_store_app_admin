class PhoneNumber {
  final int id;
  final String number;
  final String? label;
  final bool isActive;
  final String? createdAt;
  final String? updatedAt;

  PhoneNumber({
    required this.id,
    required this.number,
    this.label,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory PhoneNumber.fromJson(Map<String, dynamic> json) => PhoneNumber(
    id: json['id'] ?? 0,
    number: json['number'] ?? '',
    label: json['label'],
    isActive: json['is_active'] == 1 || json['is_active'] == true,
    createdAt: json['created_at'],
    updatedAt: json['updated_at'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'number': number,
    'label': label,
    'is_active': isActive ? 1 : 0,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
} 