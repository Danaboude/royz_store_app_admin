class OrderItem {
  final int productId;
  final String productName;
  final double productPrice;
  final int vendorId;
  final String vendorName;
  final int quantity;
  final String? deliveryStatus;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.productPrice,
    required this.vendorId,
    required this.vendorName,
    required this.quantity,
    this.deliveryStatus,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['product_id'],
    productName: json['product_name'] ?? '',
    productPrice: (json['product_price'] is int)
        ? (json['product_price'] as int).toDouble()
        : (json['product_price'] is double)
            ? json['product_price']
            : double.tryParse(json['product_price']?.toString() ?? '') ?? 0.0,
    vendorId: json['vendor_id'],
    vendorName: json['vendor_name'] ?? '',
    quantity: json['qty'] ?? json['quantity'] ?? 0,
    deliveryStatus: json['delivery_status'],
  );

  Map<String, dynamic> toJson() => {
    'product_id': productId,
    'product_name': productName,
    'product_price': productPrice,
    'vendor_id': vendorId,
    'vendor_name': vendorName,
    'quantity': quantity,
    'delivery_status': deliveryStatus,
  };
}

class Order {
  final int orderId;
  final int customerId;
  final double total;
  final String status;
  final int? addressId;
  final int paymentId;
  final String customerName;
  final String? customerPhone;
  final String? deliveryAddress;
  final int? deliveryZoneId;
  final String? deliveryNotes;
  final String paymentStatus;
  final String placedAt;
  final String paymentMethod;
  final int? deliveryId;
  final String? deliveryStatus;
  final int? deliveryProgress;
  final List<OrderItem> items;

  Order({
    required this.orderId,
    required this.customerId,
    required this.total,
    required this.status,
    this.addressId,
    required this.paymentId,
    required this.customerName,
    this.customerPhone,
    this.deliveryAddress,
    this.deliveryZoneId,
    this.deliveryNotes,
    required this.paymentStatus,
    required this.placedAt,
    required this.paymentMethod,
    this.deliveryId,
    this.deliveryStatus,
    this.deliveryProgress,
    this.items = const [],
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      orderId: json['order_id'] ?? 0,
      customerId: json['customer_id'] ?? 0,
      total: (json['total'] is int)
          ? (json['total'] as int).toDouble()
          : (json['total'] is double)
              ? json['total']
              : double.tryParse(json['total']?.toString() ?? '') ?? 0.0,
      status: json['status'] ?? '',
      addressId: json['address_id'] as int?,
      paymentId: json['payment_id'] ?? 0,
      customerName: json['customer_name'] ?? '',
      customerPhone: json['customer_phone'],
      deliveryAddress: json['delivery_address'],
      deliveryZoneId: json['delivery_zone_id'] as int?,
      deliveryNotes: json['delivery_notes'],
      paymentStatus: json['payment_status'] ?? '',
      placedAt: json['placed_at'] ?? '',
      paymentMethod: json['payment_method'] ?? '',
      deliveryId: json['delivery_id'] as int?,
      deliveryStatus: json['delivery_status'],
      deliveryProgress: json['delivery_progress'] as int?,
      items: (json['items'] as List?)?.map((e) => OrderItem.fromJson(e)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() => {
    'order_id': orderId,
    'customer_id': customerId,
    'total': total,
    'status': status,
    'address_id': addressId,
    'payment_id': paymentId,
    'customer_name': customerName,
    'customer_phone': customerPhone,
    'delivery_address': deliveryAddress,
    'delivery_zone_id': deliveryZoneId,
    'delivery_notes': deliveryNotes,
    'payment_status': paymentStatus,
    'placed_at': placedAt,
    'payment_method': paymentMethod,
    'delivery_status': deliveryStatus,
    'delivery_progress': deliveryProgress,
    'items': items.map((e) => e.toJson()).toList(),
  };
} 