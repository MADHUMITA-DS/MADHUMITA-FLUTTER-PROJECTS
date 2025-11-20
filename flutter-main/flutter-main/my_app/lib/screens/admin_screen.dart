
import 'package:async/async.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'user_form.dart';
import 'user_list.dart';
import 'auth_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _selectedIndex = 0;

  final Color primaryColor = const Color(0xFF5A45FF);
  final Color backgroundColor = const Color(0xFFF5F7FF);
  final Color cardColor = Colors.white;

  final _dbRefProducts = FirebaseDatabase.instance.ref('products');
  final _dbRefUsers = FirebaseDatabase.instance.ref('users');
  final _dbRefOrders = FirebaseDatabase.instance.ref('orders');

  final _userFormKey = GlobalKey<FormState>();
  String _userEmail = '';
  bool _isAdmin = false;
  bool _isEditing = false;
  String? _editingUserId;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // ---------- PRODUCT DIALOG ----------
  Future<void> _showProductDialog(
      {String? productId, Map<dynamic, dynamic>? product}) async {
    final formKey = GlobalKey<FormState>();
    final TextEditingController titleCtrl =
        TextEditingController(text: product?['title'] ?? '');
    final TextEditingController priceCtrl =
        TextEditingController(text: product?['price']?.toString() ?? '');
    final TextEditingController categoryCtrl =
        TextEditingController(text: product?['category'] ?? '');
    final TextEditingController imageCtrl =
        TextEditingController(text: product?['imageUrl'] ?? '');
    final isEditing = productId != null;

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(isEditing ? 'Edit Product' : 'Add Product'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextFormField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Title'),
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Required' : null,
                  ),
                  TextFormField(
                    controller: priceCtrl,
                    decoration: const InputDecoration(labelText: 'Price'),
                    keyboardType: TextInputType.number,
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Required' : null,
                  ),
                  TextFormField(
                    controller: categoryCtrl,
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),
                  TextFormField(
                    controller: imageCtrl,
                    decoration: const InputDecoration(labelText: 'Image URL'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            if (isEditing)
              TextButton(
                onPressed: () async {
                  await _dbRefProducts.child(productId).remove();
                  Navigator.pop(ctx);
                },
                child:
                    const Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState?.validate() ?? false) {
                  final data = {
                    'title': titleCtrl.text,
                    'price': double.tryParse(priceCtrl.text) ?? 0.0,
                    'category': categoryCtrl.text,
                    'imageUrl': imageCtrl.text,
                  };

                  if (isEditing) {
                    await _dbRefProducts.child(productId).update(data);
                  } else {
                    final newId = _dbRefProducts.push().key;
                    await _dbRefProducts.child(newId!).set(data);
                  }

                  Navigator.pop(ctx);
                }
              },
              child: Text(isEditing ? 'Update' : 'Save'),
            ),
          ],
        );
      },
    );
  }

  // ---------- USER HANDLERS ----------
  void _onEditUser(String id, Map<String, dynamic> user) {
    setState(() {
      _editingUserId = id;
      _userEmail = user['email'] ?? '';
      _isAdmin = user['isAdmin'] ?? false;
      _isEditing = true;
    });
  }

  void _onDeleteUser(String id) async {
    await _dbRefUsers.child(id).remove();
  }

  void _onSaveUser() async {
    if (_userFormKey.currentState?.validate() ?? false) {
      _userFormKey.currentState?.save();

      final data = {
        'email': _userEmail,
        'isAdmin': _isAdmin,
      };

      if (_isEditing && _editingUserId != null) {
        await _dbRefUsers.child(_editingUserId!).update(data);
      } else {
        final newId = _dbRefUsers.push().key;
        await _dbRefUsers.child(newId!).set(data);
      }

      _onCancelUser();
    }
  }

  void _onCancelUser() {
    setState(() {
      _editingUserId = null;
      _userEmail = '';
      _isAdmin = false;
      _isEditing = false;
    });
  }

  // ---------- UI HELPERS ----------
  Widget _buildStatCard(String title, String value, IconData icon) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 36, color: primaryColor),
          const SizedBox(height: 15),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 5),
          Text(title, style: TextStyle(color: primaryColor.withOpacity(0.7))),
        ],
      ),
    );
  }

  Widget _buildDashboard(
      int products, int orders, int users, double revenue) {
    return Container(
      color: backgroundColor,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: primaryColor,
                child:
                    const Icon(Icons.admin_panel_settings, color: Colors.white),
              ),
              const SizedBox(width: 15),
              Text(
                'Hello, Admin',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Expanded(
            child: GridView(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 1.1,
              ),
              children: [
                _buildStatCard('Products', '$products',
                    Icons.shopping_bag_outlined),
                _buildStatCard('Orders', '$orders',
                    Icons.receipt_long_outlined),
                _buildStatCard('Users', '$users', Icons.people_outline),
                _buildStatCard(
                    'Revenue', '\$$revenue', Icons.show_chart),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsTab() {
    return StreamBuilder(
      stream: _dbRefProducts.onValue,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final event = snapshot.data as DatabaseEvent;
        final data = event.snapshot.value as Map<dynamic, dynamic>?;

        if (data == null) {
          return const Center(child: Text('No products available'));
        }

        final products = data.entries.toList();

        return ListView.builder(
          itemCount: products.length,
          itemBuilder: (ctx, i) {
            final productId = products[i].key;
            final p = products[i].value as Map<dynamic, dynamic>;

            return ListTile(
              onTap: () =>
                  _showProductDialog(productId: productId, product: p),
              leading: Image.network(
                p['imageUrl'] ?? '',
                width: 50,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.broken_image),
              ),
              title: Text(p['title'] ?? ''),
              subtitle:
                  Text('\$${p['price'] ?? ''} • ${p['category'] ?? ''}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  await _dbRefProducts.child(productId!).remove();
                },
              ),
            );
          },
        );
      },
    );
  }
  Widget _buildOrdersTab() {
    return StreamBuilder(
      stream: _dbRefOrders.onValue,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final event = snapshot.data as DatabaseEvent;
        final data = event.snapshot.value as Map<dynamic, dynamic>?;

        if (data == null) {
          return const Center(child: Text('No orders available'));
        }

        final orders = data.entries.toList();

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: orders.length,
          itemBuilder: (ctx, i) {
            final orderId = orders[i].key;
            final order = orders[i].value as Map<dynamic, dynamic>;

            final userId = order['userId'] ?? 'Unknown';
            final status = order['status'] ?? 'pending';
            final total = order['total'] ?? 0.0;
            final items = (order['items'] as List?) ?? [];

            return FutureBuilder(
              future: _dbRefUsers.child(userId).get(),
              builder: (context, userSnap) {
                String userEmail = 'Unknown user';
                if (userSnap.hasData && userSnap.data!.value != null) {
                  final userData =
                      userSnap.data!.value as Map<dynamic, dynamic>;
                  userEmail = userData['email'] ?? userId;
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Order ID: $orderId',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 6),
                        Text('User: $userEmail'),
                        Text('Status: $status'),
                        Text('Total: \$$total'),
                        const SizedBox(height: 10),
                        ...items.map((item) {
                          final map = item as Map<dynamic, dynamic>;
                          return Text(
                              "- ${map['title']} x${map['quantity'] ?? 1}");
                        }),
                        const SizedBox(height: 10),
                        if (status == 'pending')
                          ElevatedButton(
                            onPressed: () async {
                              await _dbRefOrders
                                  .child(orderId!)
                                  .update({'status': 'accepted'});
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Order accepted!')),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            child: const Text('Accept Order'),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }


  // ---------- NAVIGATION ----------
  Widget _getScreen() {
    switch (_selectedIndex) {
      case 0:
        return StreamBuilder(
          stream: StreamZip(
              [_dbRefProducts.onValue, _dbRefOrders.onValue, _dbRefUsers.onValue]),
          builder: (context, snapshot) {
            int productsCount = 0, ordersCount = 0, usersCount = 0;
            double revenue = 0.0;

            if (snapshot.hasData) {
              final events = snapshot.data as List<DatabaseEvent>;
              final prodData =
                  events[0].snapshot.value as Map<dynamic, dynamic>?;
              final orderData =
                  events[1].snapshot.value as Map<dynamic, dynamic>?;
              final userData =
                  events[2].snapshot.value as Map<dynamic, dynamic>?;

              productsCount = prodData?.length ?? 0;
              ordersCount = orderData?.length ?? 0;
              usersCount = userData?.length ?? 0;

              revenue = orderData?.values.fold<double>(
                      0.0,
                      (prev, order) =>
                          prev +
                          (order['total'] != null
                              ? double.tryParse(order['total'].toString()) ??
                                  0
                              : 0)) ??
                  0.0;
            }

            return _buildDashboard(
                productsCount, ordersCount, usersCount, revenue);
          },
        );
      case 1:
        return _buildProductsTab();
      case 2:
        return _buildOrdersTab();
      case 3:
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              UserForm(
                formKey: _userFormKey,
                email: _userEmail,
                isAdmin: _isAdmin,
                isEditing: _isEditing,
                onEmailChanged: (val) =>
                    setState(() => _userEmail = val ?? ''),
                onIsAdminChanged: (val) =>
                    setState(() => _isAdmin = val),
                onSave: _onSaveUser,
                onCancel: _onCancelUser,
              ),
              const SizedBox(height: 20),
              UserList(
                usersRef: _dbRefUsers,
                onEdit: _onEditUser,
                onDelete: _onDeleteUser,
              ),
            ],
          ),
        );
      default:
        return const SizedBox();
    }
  }

  BottomNavigationBarItem _buildBottomNavItem(
      IconData icon, String label) {
    return BottomNavigationBarItem(
        icon: Icon(icon, color: primaryColor), label: label);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 1,
        centerTitle: true,
        title: Text(
          ['Dashboard', 'Products', 'Orders', 'Users'][_selectedIndex],
          style: TextStyle(color: primaryColor),
        ),
        iconTheme: IconThemeData(color: primaryColor),
        actions: [
          if (_selectedIndex == 0)
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.red),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Logout'),
                    content:
                        const Text('Are you sure you want to log out?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await FirebaseAuth.instance.signOut();
                  if (!mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const AuthScreen()),
                    (route) => false,
                  );
                }
              },
            ),
        ],
      ),
      body: _getScreen(),
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton(
              backgroundColor: primaryColor,
              onPressed: () => _showProductDialog(),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: cardColor,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: primaryColor,
        unselectedItemColor: primaryColor.withOpacity(0.5),
        type: BottomNavigationBarType.fixed,
        items: [
          _buildBottomNavItem(Icons.dashboard, 'Dashboard'),
          _buildBottomNavItem(Icons.shopping_bag_outlined, 'Products'),
          _buildBottomNavItem(Icons.receipt_long_outlined, 'Orders'),
          _buildBottomNavItem(Icons.people_outline, 'Users'),
        ],
      ),
    );
  }
}

