
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/cart_datasource.dart';
import '../../data/models/cart_item_model.dart';
import 'auth_provider.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

// ✅ Make this provider get the client lazily, after initialization
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

// Cart data source provider
final cartDataSourceProvider = Provider<CartDataSource>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return CartDataSource(client);
});

// Cart items provider - make it auto-dispose to avoid early initialization
final cartProvider = StateNotifierProvider.autoDispose<CartNotifier, AsyncValue<List<CartItemModel>>>((ref) {
  final dataSource = ref.watch(cartDataSourceProvider);
  final userId = ref.watch(currentUserProvider).value?.id;
  return CartNotifier(dataSource, userId);
});

class CartNotifier extends StateNotifier<AsyncValue<List<CartItemModel>>> {
  CartNotifier(this._dataSource, this._userId) : super(const AsyncValue.loading()) {
    if (_userId != null) {
      loadCart();
    } else {
      state = const AsyncValue.data([]);
    }
  }
  
  final CartDataSource _dataSource;
  final String? _userId;
  
  Future<void> loadCart() async {
    if (_userId == null) {
      state = const AsyncValue.data([]);
      return;
    }
    
    state = const AsyncValue.loading();
    try {
      final items = await _dataSource.getCartItems(_userId!);
      state = AsyncValue.data(items);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
  
  Future<void> addToCart(String productId, {int quantity = 1}) async {
    if (_userId == null) return;
    
    try {
      await _dataSource.addToCart(
        userId: _userId!,
        productId: productId,
        quantity: quantity,
      );
      await loadCart();
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> updateQuantity(String cartItemId, int quantity) async {
    if (_userId == null) return;
    
    try {
      await _dataSource.updateCartItemQuantity(
        userId: _userId!,
        cartItemId: cartItemId,
        quantity: quantity,
      );
      await loadCart();
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> removeItem(String cartItemId) async {
    if (_userId == null) return;
    
    try {
      await _dataSource.removeFromCart(
        userId: _userId!,
        cartItemId: cartItemId,
      );
      await loadCart();
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> clearCart() async {
    if (_userId == null) return;
    
    try {
      await _dataSource.clearCart(_userId!);
      state = const AsyncValue.data([]);
    } catch (e) {
      rethrow;
    }
  }
}

// Cart total provider
final cartTotalProvider = Provider.autoDispose<double>((ref) {
  final cart = ref.watch(cartProvider).value ?? [];
  return cart.fold<double>(0, (sum, item) => sum + item.subtotal);
});

// Cart count provider
final cartCountProvider = Provider.autoDispose<int>((ref) {
  final cart = ref.watch(cartProvider).value ?? [];
  return cart.fold<int>(0, (sum, item) => sum + item.quantity);
});