import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/product.dart';

class ProductProvider with ChangeNotifier {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  List<Product> _products = [];

  List<Product> get products => _products;

  // 👇 Dynamic categories
  List<String> get categories {
    final uniqueCategories = _products.map((p) => p.category).toSet().toList();
    uniqueCategories.sort();
    return ['All', ...uniqueCategories]; // Always include "All"
  }

  // ✅ Constructor
  ProductProvider() {
    print('[ProductProvider] Initialized');
    listenToProducts();
  }

  // ✅ Firebase listener
  void listenToProducts() {
    print('[ProductProvider] Listening to product changes...');
    _dbRef
        .child('products')
        .onValue
        .listen(
          (event) {
            final snapshotValue = event.snapshot.value;
            print('[ProductProvider] Raw snapshot: $snapshotValue');

            _products = [];

            if (snapshotValue != null && snapshotValue is Map) {
              snapshotValue.forEach((key, value) {
                if (value is Map) {
                  try {
                    final productMap = Map<String, dynamic>.from(value);
                    final product = Product.fromMap(productMap);
                    _products.add(product);
                    print('[ProductProvider] Loaded product: ${product.id}');
                  } catch (e) {
                    print(
                      '[ProductProvider] Error parsing product at key "$key": $e',
                    );
                  }
                }
              });
            } else {
              print('[ProductProvider] No valid product data found.');
            }

            print('[ProductProvider] Total products: ${_products.length}');
            notifyListeners();
          },
          onError: (error) {
            print('[ProductProvider] Firebase stream error: $error');
          },
        );
  }

  // ✅ Fixed addProduct method (no local _products.add)
  Future<void> addProduct(Product product, String s) async {
    try {
      await _dbRef.child('products/${product.id}').set(product.toMap());
      print('[ProductProvider] Product added to Firebase: ${product.id}');
      // No need to update _products or call notifyListeners()
    } catch (e) {
      print('[ProductProvider] Error adding product: $e');
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      await _dbRef.child('products/${product.id}').update(product.toMap());
      int index = _products.indexWhere((p) => p.id == product.id);
      if (index >= 0) {
        _products[index] = product;
        print('[ProductProvider] Product updated: ${product.id}');
        notifyListeners();
      }
    } catch (e) {
      print('[ProductProvider] Error updating product: $e');
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _dbRef.child('products/$id').remove();
      _products.removeWhere((p) => p.id == id);
      print('[ProductProvider] Product deleted: $id');
      notifyListeners();
    } catch (e) {
      print('[ProductProvider] Error deleting product: $e');
    }
  }
}
