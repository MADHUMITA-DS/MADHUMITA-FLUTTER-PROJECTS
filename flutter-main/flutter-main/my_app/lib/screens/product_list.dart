import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ProductList extends StatelessWidget {
  final DatabaseReference productsRef;
  final void Function(String id, Map product) onEdit;
  final void Function(String id) onDelete;

  const ProductList({
    super.key,
    required this.productsRef,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: productsRef.onValue,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('❌ Error loading products'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final snapshotValue = snapshot.data?.snapshot.value;

        if (snapshotValue == null || snapshotValue is! Map) {
          return const Center(child: Text('No products found'));
        }

        final Map<dynamic, dynamic> data = snapshotValue;
        final List<MapEntry<dynamic, dynamic>> products = data.entries.toList();

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final id = products[index].key.toString();
            final rawProduct = products[index].value;

            if (rawProduct is! Map) {
              return const SizedBox(); // skip invalid entries
            }

            final product = Map<String, dynamic>.from(rawProduct);
            final price = product['price'];
            final priceText = (price is num)
                ? price.toDouble().toStringAsFixed(2)
                : '0.00';

            return Card(
              child: ListTile(
                leading: (product['imageUrl'] != null && product['imageUrl'].toString().isNotEmpty)
                    ? Image.network(
                        product['imageUrl'],
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.broken_image),
                      )
                    : const Icon(Icons.image_not_supported),
                title: Text(product['title'] ?? 'No title'),
                subtitle: Text('\$$priceText'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => onEdit(id, product),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => onDelete(id),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
