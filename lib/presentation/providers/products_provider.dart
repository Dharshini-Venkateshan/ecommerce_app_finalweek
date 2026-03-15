
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/products_datasource.dart';
import '../../data/models/product_model.dart';

// Products data source provider
final productsDataSourceProvider = Provider<ProductsDataSource>((ref) {
  return ProductsDataSource();
});

// All products provider
final productsProvider = StateNotifierProvider<ProductsNotifier, AsyncValue<List<ProductModel>>>((ref) {
  final dataSource = ref.watch(productsDataSourceProvider);
  return ProductsNotifier(dataSource);
});

class ProductsNotifier extends StateNotifier<AsyncValue<List<ProductModel>>> {
  ProductsNotifier(this._dataSource) : super(const AsyncValue.loading()) {
    loadProducts();
  }
  
  final ProductsDataSource _dataSource;
  
  Future<void> loadProducts({String? category}) async {
    state = const AsyncValue.loading();
    try {
      final products = await _dataSource.getProducts(category: category);
      state = AsyncValue.data(products);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
  
  Future<void> addProduct({
    required String name,
    required String description,
    required double price,
    required int stockQuantity,
    String? imageUrl,
    String? categoryId, String? category,  // ✅ CHANGED: category -> categoryId
  }) async {
    try {
      await _dataSource.createProduct(
        name: name,
        description: description,
        price: price,
        stockQuantity: stockQuantity,
        imageUrl: imageUrl,
        categoryId: categoryId,  // ✅ CHANGED
      );
      await loadProducts();
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> updateProduct({
    required String productId,
    String? name,
    String? description,
    double? price,
    int? stockQuantity,
    String? imageUrl,
    String? categoryId, String? category,  // ✅ CHANGED: category -> categoryId
  }) async {
    try {
      await _dataSource.updateProduct(
        productId: productId,
        name: name,
        description: description,
        price: price,
        stockQuantity: stockQuantity,
        imageUrl: imageUrl,
        categoryId: categoryId,  // ✅ CHANGED
      );
      await loadProducts();
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> deleteProduct(String productId) async {
    try {
      await _dataSource.deleteProduct(productId);
      await loadProducts();
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> searchProducts(String query) async {
    state = const AsyncValue.loading();
    try {
      final products = await _dataSource.searchProducts(query);
      state = AsyncValue.data(products);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

// Single product provider
final productProvider = FutureProvider.family<ProductModel, String>((ref, productId) async {
  final dataSource = ref.watch(productsDataSourceProvider);
  return dataSource.getProduct(productId);
});

// Categories provider
final categoriesProvider = FutureProvider<List<String>>((ref) async {
  final dataSource = ref.watch(productsDataSourceProvider);
  return dataSource.getCategories();
});

// Selected category provider
final selectedCategoryProvider = StateProvider<String?>((ref) => null);