// lib/data/datasources/orders_datasource.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ecommerce_app/data/models/order_model.dart';
import 'package:ecommerce_app/data/models/cart_item_model.dart';

class OrdersDatasource {
  final SupabaseClient _client;

  OrdersDatasource(this._client);

  /// Place a new order — inserts into `orders` then `order_items`.
  Future<OrderModel> placeOrder({
    required String userId,
    required List<CartItemModel> cartItems,
    required double totalAmount,
    required String shippingAddress,
    required String phoneNumber,
    required String paymentMethod,
  }) async {
    // 1. Insert the order header
    final orderResponse = await _client
        .from('orders')
        .insert({
          'user_id': userId,
          'total_amount': totalAmount,
          'shipping_address': shippingAddress,
          'phone_number': phoneNumber,
          'payment_method': paymentMethod,
          'status': 'pending',
        })
        .select()
        .single();

    final orderId = orderResponse['id'] as String;

    // 2. Insert each cart item into order_items
    final orderItemsJson = cartItems.map((item) {
      final product = item.product;
      return {
        'order_id': orderId,
        'product_id': item.productId,
        'product_name': product?.name ?? 'Unknown',
        'product_price': product?.price ?? 0.0,
        'quantity': item.quantity,
        'subtotal': item.subtotal,
        'image_url': product?.imageUrl,
      };
    }).toList();

    await _client.from('order_items').insert(orderItemsJson);

    // 3. Fetch the full order with items and return
    return getOrderById(orderId);
  }

  /// Fetch all orders for a given user with their items, newest first.
  Future<List<OrderModel>> getOrdersForUser(String userId) async {
    final response = await _client
        .from('orders')
        .select('*, order_items(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fetch a single order by ID with its items.
  Future<OrderModel> getOrderById(String orderId) async {
    final response = await _client
        .from('orders')
        .select('*, order_items(*)')
        .eq('id', orderId)
        .single();

    return OrderModel.fromJson(response);
  }
}