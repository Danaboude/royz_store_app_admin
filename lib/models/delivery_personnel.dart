class DeliveryPersonnel {
  final int deliveryId;
  final String name;
  final String email;
  final String phone;
  final String zone;
  final String vehicleType;
  final String vehicleNumber;
  final bool isAvailable;
  final double? rating;
  final int? totalDeliveries;
  final bool isVerified;

  DeliveryPersonnel({
    required this.deliveryId,
    required this.name,
    required this.email,
    required this.phone,
    required this.zone,
    required this.vehicleType,
    required this.vehicleNumber,
    required this.isAvailable,
    this.rating,
    this.totalDeliveries,
    required this.isVerified,
  });

  factory DeliveryPersonnel.fromJson(Map<String, dynamic> json) => DeliveryPersonnel(
    deliveryId: json['delivery_id'] ?? 0,
    name: json['name'] ?? '',
    email: json['email'] ?? '',
    phone: json['phone'] ?? '',
    zone: json['zone'] ?? '',
    vehicleType: json['vehicle_type'] ?? '',
    vehicleNumber: json['vehicle_number'] ?? '',
    isAvailable: json['is_available'] == 1 || json['is_available'] == true,
    rating: json['rating'] != null ? double.tryParse(json['rating'].toString()) : null,
    totalDeliveries: json['total_deliveries'],
    isVerified: json['is_verified'] == 1 || json['is_verified'] == true,
  );

  Map<String, dynamic> toJson() => {
    'delivery_id': deliveryId,
    'name': name,
    'email': email,
    'phone': phone,
    'zone': zone,
    'vehicle_type': vehicleType,
    'vehicle_number': vehicleNumber,
    'is_available': isAvailable ? 1 : 0,
    'rating': rating,
    'total_deliveries': totalDeliveries,
    'is_verified': isVerified ? 1 : 0,
  };
} 