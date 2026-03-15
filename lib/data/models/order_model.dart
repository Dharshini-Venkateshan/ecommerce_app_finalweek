// lib/data/models/order_model.dart

class OrderItemSnapshot {
  final String productId;
  final String productName;
  final double price;
  final int quantity;
  final double subtotal;
  final String? imageUrl;

  const OrderItemSnapshot({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.subtotal,
    this.imageUrl,
  });

  factory OrderItemSnapshot.fromJson(Map<String, dynamic> json) =>
      OrderItemSnapshot(
        productId: json['product_id'] as String,
        productName: json['product_name'] as String,
        price: (json['product_price'] as num).toDouble(),
        quantity: json['quantity'] as int,
        subtotal: (json['subtotal'] as num).toDouble(),
        imageUrl: json['image_url'] as String?,
      );
}

class OrderModel {
  final String id;
  final String userId;
  final List<OrderItemSnapshot> items;
  final double totalAmount;
  final String shippingAddress;
  final String phoneNumber;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.shippingAddress,
    required this.phoneNumber,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    // Supabase returns nested order_items as a list under 'order_items'
    final rawItems = json['order_items'];
    List<OrderItemSnapshot> parsedItems = [];
    if (rawItems is List) {
      parsedItems = rawItems
          .map((e) => OrderItemSnapshot.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return OrderModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      items: parsedItems,
      totalAmount: (json['total_amount'] as num).toDouble(),
      shippingAddress: json['shipping_address'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      paymentMethod: json['payment_method'] as String? ?? 'COD',
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  String get formattedTotal => '\$${totalAmount.toStringAsFixed(2)}';

  String get statusLabel {
    switch (status) {
      case 'pending':    return 'Pending';
      case 'confirmed':  return 'Confirmed';
      case 'shipped':    return 'Shipped';
      case 'delivered':  return 'Delivered';
      case 'cancelled':  return 'Cancelled';
      default:           return status;
    }
  }
}