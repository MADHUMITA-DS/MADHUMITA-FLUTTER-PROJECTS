import 'package:flutter/foundation.dart';
import '../models/product.dart';

class CartItem {
  final String id;
  final Product product;
  int quantity;

  CartItem({
    required this.id,
    required this.product,
    required this.quantity,
  });

  double get subtotal => product.price * quantity; // ✅ subtotal
}

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};

  // Expose a copy to prevent external mutation
  Map<String, CartItem> get items => {..._items};

  // Number of unique products
  int get itemCount => _items.length;

  // Total quantity of all items
  int get totalItems =>
      _items.values.fold(0, (sum, item) => sum + item.quantity); // ✅ total qty

  // Total price of all items
  double get totalPrice {
    double total = 0.0;
    _items.forEach((_, item) {
      total += item.subtotal;
    });
    return total;
  }

  // Check if a product is in cart
  bool containsProduct(String productId) => _items.containsKey(productId);

  // Add item or increment quantity
  void addItem(Product product, int quantity) {
    if (_items.containsKey(product.id)) {
      _items.update(product.id, (existing) {
        existing.quantity += quantity;
        return existing;
      });
    } else {
      _items[product.id] = CartItem(
        id: product.id,
        product: product,
        quantity: quantity,
      );
    }
    notifyListeners();
  }

  // Set exact quantity
  void updateQuantity(String productId, int quantity) {
    if (!_items.containsKey(productId)) return;

    if (quantity <= 0) {
      _items.remove(productId);
    } else {
      _items.update(productId, (existing) {
        existing.quantity = quantity;
        return existing;
      });
    }
    notifyListeners();
  }

  // Decrease quantity by 1
  void removeSingleItem(String productId) {
    if (!_items.containsKey(productId)) return;

    final existing = _items[productId]!;
    if (existing.quantity > 1) {
      existing.quantity -= 1;
      _items.update(productId, (_) => existing);
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  // Remove whole item
  void removeItem(String productId) {
    if (_items.containsKey(productId)) {
      _items.remove(productId);
      notifyListeners();
    }
  }

  // Clear entire cart
  void clear() {
    _items.clear();
    notifyListeners();
  }

  // Apply discount (percentage)
  double applyDiscount(double percent) {
    final discount = totalPrice * (percent / 100);
    return totalPrice - discount;
  }

  // Merge another cart into this cart
  void mergeCart(Map<String, CartItem> otherCart) {
    otherCart.forEach((key, item) {
      if (_items.containsKey(key)) {
        _items[key]!.quantity += item.quantity;
      } else {
        _items[key] = item;
      }
    });
    notifyListeners();
  }
}
