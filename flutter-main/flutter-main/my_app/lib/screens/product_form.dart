import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_providers.dart';

class ProductForm extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final String id;
  final String title;
  final String price;
  final String imageUrl;
  final String description;
  final String category;
  final bool isEditing;

  final void Function(String) onIdChanged;
  final void Function(String) onTitleChanged;
  final void Function(String) onPriceChanged;
  final void Function(String) onImageUrlChanged;
  final void Function(String) onDescriptionChanged;
  final void Function(String) onCategoryChanged;

  final VoidCallback onSave;
  final VoidCallback onCancel;

  const ProductForm({
    super.key,
    required this.formKey,
    required this.id,
    required this.title,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.category,
    required this.isEditing,
    required this.onIdChanged,
    required this.onTitleChanged,
    required this.onPriceChanged,
    required this.onImageUrlChanged,
    required this.onDescriptionChanged,
    required this.onCategoryChanged,
    required this.onSave,
    required this.onCancel,
  });

  @override
  _ProductFormState createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  late TextEditingController _idController;
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _imageUrlController;
  late TextEditingController _priceController;
  late TextEditingController _categoryController;

  @override
  void initState() {
    super.initState();
    _idController = TextEditingController(text: widget.id);
    _titleController = TextEditingController(text: widget.title);
    _descriptionController = TextEditingController(text: widget.description);
    _imageUrlController = TextEditingController(text: widget.imageUrl);
    _priceController = TextEditingController(text: widget.price);
    _categoryController = TextEditingController(text: widget.category);
  }

  @override
  void dispose() {
    _idController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final availableCategories = productProvider.categories
        .where((cat) => cat != 'All')
        .toList();

    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isEditing ? 'Edit Product' : 'Add Product',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          // ✅ Product ID
          TextFormField(
            controller: _idController,
            decoration: const InputDecoration(labelText: 'Product ID (e.g. p2)'),
            validator: (val) => val == null || val.isEmpty ? 'Required' : null,
            onChanged: widget.onIdChanged,
          ),

          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Title'),
            validator: (val) => val == null || val.isEmpty ? 'Required' : null,
            onChanged: widget.onTitleChanged,
          ),

          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Description'),
            maxLines: 2,
            validator: (val) => val == null || val.isEmpty ? 'Required' : null,
            onChanged: widget.onDescriptionChanged,
          ),

          TextFormField(
            controller: _imageUrlController,
            decoration: const InputDecoration(labelText: 'Image URL'),
            validator: (val) => val == null || val.isEmpty ? 'Required' : null,
            onChanged: widget.onImageUrlChanged,
          ),

          TextFormField(
            controller: _priceController,
            decoration: const InputDecoration(labelText: 'Price'),
            keyboardType: TextInputType.number,
            validator: (val) {
              if (val == null || val.isEmpty) return 'Required';
              if (double.tryParse(val) == null) return 'Invalid number';
              return null;
            },
            onChanged: widget.onPriceChanged,
          ),

          DropdownButtonFormField<String>(
            value: availableCategories.contains(_categoryController.text)
                ? _categoryController.text
                : null,
            decoration: const InputDecoration(labelText: 'Category'),
            items: availableCategories
                .map((cat) => DropdownMenuItem(
                      value: cat,
                      child: Text(cat),
                    ))
                .toList(),
            onChanged: (value) {
              if (value != null) {
                _categoryController.text = value;
                widget.onCategoryChanged(value);
              }
            },
            validator: (val) =>
                val == null || val.isEmpty ? 'Required' : null,
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: widget.onCancel,
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: widget.onSave,
                child: Text(widget.isEditing ? 'Update' : 'Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
