import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cart_item_model.dart';

class CartDataSource {
  final SupabaseClient _supabase;

  CartDataSource(this._supabase);

  Future<List<CartItemModel>> getCartItems(String userId) async {
    final response = await _supabase
        .from('cart_items')
        .select('*, product:products(*)')
        .eq('user_id', userId);

    final data = response as List<dynamic>? ?? [];
    return data
        .map((e) => CartItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<CartItemModel> addToCart({
    required String userId,
    required String productId,
    int quantity = 1,
  }) async {
    // Check if item already exists
    final existing = await _supabase
        .from('cart_items')
        .select()
        .eq('user_id', userId)
        .eq('product_id', productId)
        .maybeSingle();

    if (existing != null) {
      // Update quantity and return updated item with product relation
      final response = await _supabase
          .from('cart_items')
          .update({'quantity': (existing['quantity'] as int) + quantity})
          .eq('id', existing['id'])
          .select('*, product:products(*)')
          .single();

      return CartItemModel.fromJson(Map<String, dynamic>.from(response as Map));
    } else {
      // Insert new
      final response = await _supabase
          .from('cart_items')
          .insert({
            'user_id': userId,
            'product_id': productId,
            'quantity': quantity,
          })
          .select('*, product:products(*)')
          .single();

      return CartItemModel.fromJson(Map<String, dynamic>.from(response as Map));
    }
  }

  Future<void> updateCartItemQuantity({
    required String userId,
    required String cartItemId,
    required int quantity,
  }) async {
    await _supabase
        .from('cart_items')
        .update({'quantity': quantity})
        .match({'id': cartItemId, 'user_id': userId});
  }

  Future<void> removeFromCart({
    required String userId,
    required String cartItemId,
  }) async {
    await _supabase
        .from('cart_items')
        .delete()
        .match({'id': cartItemId, 'user_id': userId});
  }

  Future<void> clearCart(String userId) async {
    await _supabase.from('cart_items').delete().eq('user_id', userId);
  }

  Stream<List<CartItemModel>> watchCart(String userId) {
    return _supabase
        .from('cart_items')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .asyncMap((data) async {
      final items = <CartItemModel>[];
      for (final item in data) {
        // If product relation is already included in the stream payload, prefer that.

        final mapItem = Map<String, dynamic>.from(item as Map);
if (mapItem.containsKey('product')) {
  items.add(CartItemModel.fromJson(mapItem));
  continue;
}

        // Otherwise fetch product and attach it
        final product = await _supabase
            .from('products')
            .select()
            .eq('id', item['product_id'])
            .maybeSingle();

        final merged = Map<String, dynamic>.from(item as Map);
        if (product != null) merged['product'] = product;
        items.add(CartItemModel.fromJson(merged));
      }
      return items;
    });
  }
}