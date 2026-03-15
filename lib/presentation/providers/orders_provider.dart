// lib/presentation/providers/orders_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ecommerce_app/data/datasources/orders_datasources.dart';
import 'package:ecommerce_app/data/models/cart_item_model.dart';
import 'package:ecommerce_app/data/models/order_model.dart';
import 'auth_provider.dart';

// ── Datasource provider ───────────────────────────────────────────────────────
final ordersDatasourceProvider = Provider<OrdersDatasource>((ref) {
  return OrdersDatasource(Supabase.instance.client);
});

// ── Orders list provider (user's order history) ───────────────────────────────
final ordersProvider =
    AsyncNotifierProvider<OrdersNotifier, List<OrderModel>>(() {
  return OrdersNotifier();
});

class OrdersNotifier extends AsyncNotifier<List<OrderModel>> {
  @override
  Future<List<OrderModel>> build() async {
    final userId = ref.watch(currentUserProvider).value?.id;
    if (userId == null) return [];
    return ref.read(ordersDatasourceProvider).getOrdersForUser(userId);
  }

  /// Place a new order, clear the cart, then refresh order history.
  Future<OrderModel> placeOrder({
    required List<CartItemModel> cartItems,
    required double totalAmount,
    required String shippingAddress,
    required String phoneNumber,
    required String paymentMethod,
  }) async {
    final userId = ref.read(currentUserProvider).value?.id;
    if (userId == null) throw Exception('User not authenticated');

    final datasource = ref.read(ordersDatasourceProvider);

    final order = await datasource.placeOrder(
      userId: userId,
      cartItems: cartItems,
      totalAmount: totalAmount,
      shippingAddress: shippingAddress,
      phoneNumber: phoneNumber,
      paymentMethod: paymentMethod,
    );

    // Refresh order list
    ref.invalidateSelf();

    return order;
  }
}