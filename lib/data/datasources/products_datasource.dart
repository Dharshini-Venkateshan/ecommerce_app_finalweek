import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';

class ProductsDataSource {
  SupabaseClient get _client => Supabase.instance.client;
  
  // Get all products with category names
  Future<List<ProductModel>> getProducts({
    String? category,
    int? limit,
    int? offset,
  }) async {
    try {
      // ✅ JOIN with categories table to get category name
      PostgrestFilterBuilder query = _client
          .from('products')
          .select('''
            *,
            categories!category_id (
              name
            )
          ''');
      
      if (category != null && category.isNotEmpty) {
        // Filter by category name through the join
        query = query.eq('categories.name', category);
      }
      
      PostgrestTransformBuilder orderedQuery = query.order('created_at', ascending: false);
      
      if (limit != null) {
        orderedQuery = orderedQuery.limit(limit);
      }
      
      if (offset != null) {
        orderedQuery = orderedQuery.range(offset, offset + (limit ?? 10) - 1);
      }
      
      final response = await orderedQuery;
      
      // ✅ Map response and add category_name field
      return (response as List).map((json) {
        // Extract category name from joined data
        final categoryName = json['categories']?['name'] as String?;
        
        // Add category_name to the JSON
        final modifiedJson = Map<String, dynamic>.from(json);
        modifiedJson['category_name'] = categoryName;
        
        return ProductModel.fromJson(modifiedJson);
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch products: $e');
    }
  }
  
  // Get single product with category name
  Future<ProductModel> getProduct(String productId) async {
    try {
      final response = await _client
          .from('products')
          .select('''
            *,
            categories!category_id (
              name
            )
          ''')
          .eq('id', productId)
          .single();
      
      // ✅ Add category_name to response
      final categoryName = response['categories']?['name'] as String?;
      response['category_name'] = categoryName;
      
      return ProductModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch product: $e');
    }
  }
  
  // Create product (admin only)
  Future<ProductModel> createProduct({
    required String name,
    required String description,
    required double price,
    required int stockQuantity,
    String? imageUrl,
    String? categoryId,  // ✅ Use categoryId instead of category
  }) async {
    try {
      final response = await _client.from('products').insert({
        'name': name,
        'description': description,
        'price': price,
        'stock_quantity': stockQuantity,
        'image_url': imageUrl,
        'category_id': categoryId,  // ✅ Changed from 'category' to 'category_id'
      }).select('''
        *,
        categories!category_id (
          name
        )
      ''').single();
      
      // ✅ Add category_name to response
      final categoryName = response['categories']?['name'] as String?;
      response['category_name'] = categoryName;
      
      return ProductModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create product: $e');
    }
  }
  
  // Update product (admin only)
  Future<ProductModel> updateProduct({
    required String productId,
    String? name,
    String? description,
    double? price,
    int? stockQuantity,
    String? imageUrl,
    String? categoryId,  // ✅ Use categoryId instead of category
  }) async {
    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (name != null) updates['name'] = name;
      if (description != null) updates['description'] = description;
      if (price != null) updates['price'] = price;
      if (stockQuantity != null) updates['stock_quantity'] = stockQuantity;
      if (imageUrl != null) updates['image_url'] = imageUrl;
      if (categoryId != null) updates['category_id'] = categoryId;  // ✅ Changed
      
      final response = await _client
          .from('products')
          .update(updates)
          .eq('id', productId)
          .select('''
            *,
            categories!category_id (
              name
            )
          ''')
          .single();
      
      // ✅ Add category_name to response
      final categoryName = response['categories']?['name'] as String?;
      response['category_name'] = categoryName;
      
      return ProductModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }
  
  // Delete product (admin only)
  Future<void> deleteProduct(String productId) async {
    try {
      await _client
          .from('products')
          .delete()
          .eq('id', productId);
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }
  
  // Search products with category names
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final response = await _client
          .from('products')
          .select('''
            *,
            categories!category_id (
              name
            )
          ''')
          .or('name.ilike.%$query%,description.ilike.%$query%')
          .order('created_at', ascending: false);
      
      // ✅ Map response and add category_name field
      return (response as List).map((json) {
        final categoryName = json['categories']?['name'] as String?;
        final modifiedJson = Map<String, dynamic>.from(json);
        modifiedJson['category_name'] = categoryName;
        return ProductModel.fromJson(modifiedJson);
      }).toList();
    } catch (e) {
      throw Exception('Failed to search products: $e');
    }
  }
  
  // Get categories from categories table
  Future<List<String>> getCategories() async {
    try {
      final response = await _client
          .from('categories')  // ✅ Query categories table directly
          .select('name')
          .order('name', ascending: true);
      
      return (response as List)
          .map((e) => e['name'] as String)
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch categories: $e');
    }
  }
  
  // Subscribe to product changes (realtime)
  RealtimeChannel subscribeToProducts(
    void Function(ProductModel product) onInsert,
    void Function(ProductModel product) onUpdate,
    void Function(String productId) onDelete,
  ) {
    final channel = _client.channel('products-changes');
    
    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'products',
          callback: (payload) {
            final product = ProductModel.fromJson(payload.newRecord);
            onInsert(product);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'products',
          callback: (payload) {
            final product = ProductModel.fromJson(payload.newRecord);
            onUpdate(product);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: 'products',
          callback: (payload) {
            final productId = payload.oldRecord['id'] as String;
            onDelete(productId);
          },
        )
        .subscribe();
    
    return channel;
  }
}