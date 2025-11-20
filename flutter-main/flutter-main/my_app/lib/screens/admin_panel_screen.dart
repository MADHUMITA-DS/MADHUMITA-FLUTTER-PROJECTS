import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'product_list.dart';
import 'product_form.dart';
import 'user_list.dart';
import 'user_form.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  _AdminPanelScreenState createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final _productsRef = FirebaseDatabase.instance.ref('products');
  final _usersRef = FirebaseDatabase.instance.ref('users');

  // PRODUCT form state
  final _productFormKey = GlobalKey<FormState>();
  String _productId = ''; // ✅ NEW FIELD for product ID
  String _title = '';
  String _description = '';
  String _imageUrl = '';
  String _price = '';
  String _category = 'Uncategorized';

  bool _isEditingProduct = false;
  String? _editProductId;

  // USER form state
  final _userFormKey = GlobalKey<FormState>();
  String _userEmail = '';
  bool _userIsAdmin = false;
  bool _isEditingUser = false;
  String? _editUserId;

  // ✅ Save product
  void _saveProductForm() {
    if (!(_productFormKey.currentState?.validate() ?? false)) return;
    _productFormKey.currentState?.save();

    final priceValue = double.tryParse(_price);
    if (priceValue == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid price')));
      return;
    }

    final productData = {
      'id': _productId, // ✅ include id
      'title': _title,
      'description': _description,
      'imageUrl': _imageUrl,
      'price': priceValue,
      'category': _category,
    };

    if (_isEditingProduct && _editProductId != null) {
      _productsRef.child(_editProductId!).update(productData);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product updated successfully')),
      );
    } else {
      // ✅ Save product with user-defined id instead of Firebase push()
      if (_productId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter Product ID')),
        );
        return;
      }

      _productsRef.child(_productId).set(productData);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product added successfully')),
      );
    }

    _clearProductForm();
  }

  void _clearProductForm() {
    _productFormKey.currentState?.reset();
    setState(() {
      _productId = '';
      _title = '';
      _description = '';
      _imageUrl = '';
      _price = '';
      _category = 'Uncategorized';
      _isEditingProduct = false;
      _editProductId = null;
    });
  }

  void _startEditProduct(String id, Map product) {
    setState(() {
      _isEditingProduct = true;
      _editProductId = id;
      _productId = product['id'] ?? id; // ✅ retain id
      _title = product['title'] ?? '';
      _description = product['description'] ?? '';
      _imageUrl = product['imageUrl'] ?? '';
      _price = (product['price'] ?? '').toString();
      _category = product['category'] ?? 'Uncategorized';
    });
  }

  void _deleteProduct(String id) {
    _productsRef.child(id).remove();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Product deleted')));
  }

  // USER functions
  void _saveUserForm() {
    if (!(_userFormKey.currentState?.validate() ?? false)) return;
    _userFormKey.currentState?.save();

    final nowIso = DateTime.now().toUtc().toIso8601String();

    final userData = {
      'email': _userEmail,
      'isAdmin': _userIsAdmin,
      'updatedAt': nowIso,
      if (!_isEditingUser) 'createdAt': nowIso,
    };

    if (_isEditingUser && _editUserId != null) {
      _usersRef.child(_editUserId!).update(userData);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User updated successfully')),
      );
    } else {
      final newId = _usersRef.push().key!;
      _usersRef.child(newId).set(userData);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User added successfully')));
    }

    _clearUserForm();
  }

  void _clearUserForm() {
    _userFormKey.currentState?.reset();
    setState(() {
      _userEmail = '';
      _userIsAdmin = false;
      _isEditingUser = false;
      _editUserId = null;
    });
  }

  void _startEditUser(String id, Map user) {
    setState(() {
      _isEditingUser = true;
      _editUserId = id;
      _userEmail = user['email'] ?? '';
      _userIsAdmin = user['isAdmin'] ?? false;
    });
  }

  void _deleteUser(String id) {
    _usersRef.child(id).remove();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('User deleted')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Panel')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Products',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ProductList(
              productsRef: _productsRef,
              onEdit: _startEditProduct,
              onDelete: _deleteProduct,
            ),

            const Divider(height: 32),

            // ✅ Product form with ID
            ProductForm(
              formKey: _productFormKey,
              id: _productId, // ✅ added field
              title: _title,
              price: _price,
              imageUrl: _imageUrl,
              description: _description,
              category: _category,
              isEditing: _isEditingProduct,
              onIdChanged: (val) => setState(() => _productId = val),
              onTitleChanged: (val) => setState(() => _title = val),
              onPriceChanged: (val) => setState(() => _price = val),
              onImageUrlChanged: (val) => setState(() => _imageUrl = val),
              onDescriptionChanged: (val) => setState(() => _description = val),
              onCategoryChanged: (val) => setState(() => _category = val),
              onSave: _saveProductForm,
              onCancel: _clearProductForm,
            ),

            const Divider(height: 32),

            const Text(
              'Users',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            UserList(
              usersRef: _usersRef,
              onEdit: _startEditUser,
              onDelete: _deleteUser,
            ),

            const Divider(height: 32),

            UserForm(
              formKey: _userFormKey,
              email: _userEmail,
              isAdmin: _userIsAdmin,
              isEditing: _isEditingUser,
              onEmailChanged: (val) => setState(() => _userEmail = val ?? ''),
              onIsAdminChanged: (val) => setState(() => _userIsAdmin = val),
              onSave: _saveUserForm,
              onCancel: _clearUserForm,
            ),
          ],
        ),
      ),
    );
  }
}
