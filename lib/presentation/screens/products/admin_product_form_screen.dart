
import 'package:flutter/material.dart';
import '../../../data/models/product_model.dart';

typedef Product = ProductModel;
class AdminProductFormScreen extends StatelessWidget {
  final Product? product;

  const AdminProductFormScreen({super.key, this.product});

  @override
  Widget build(BuildContext context) {
    final isEditing = product != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Product' : 'New Product'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextFormField(
              initialValue: product?.name ?? '',
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextFormField(
              initialValue: product?.description ?? '',
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            TextFormField(
              initialValue: product?.price.toString() ?? '',
              decoration: const InputDecoration(labelText: 'Price'),
              keyboardType: TextInputType.number,
            ),
            TextFormField(
              initialValue: product?.stockQuantity.toString() ?? '',
              decoration: const InputDecoration(labelText: 'Stock Quantity'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (isEditing) {
                  
                } else {
                  
                }
              },
              child: Text(isEditing ? 'Update Product' : 'Create Product'),
            ),
          ],
        ),
      ),
    );
  }
}