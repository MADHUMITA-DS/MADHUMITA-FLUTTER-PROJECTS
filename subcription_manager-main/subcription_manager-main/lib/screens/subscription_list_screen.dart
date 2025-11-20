// screens/subscription_list_screen.dart
// ignore_for_file: prefer_const_constructors, avoid_print, unused_element

import 'package:flutter/material.dart';
import '../backend/db_helper.dart';
import 'add_subscription_screen.dart';

class SubscriptionListScreen extends StatefulWidget {
  final int userId;

  const SubscriptionListScreen({Key? key, required this.userId}) : super(key: key);

  @override
  _SubscriptionListScreenState createState() => _SubscriptionListScreenState();
}

class _SubscriptionListScreenState extends State<SubscriptionListScreen> {
  List<Map<String, dynamic>> _subscriptions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    print('=== SUBSCRIPTION LIST INIT ===');
    print('User ID: ${widget.userId}');
    _loadSubscriptionsWithDebug();
  }

  Future<void> _loadSubscriptionsWithDebug() async {
    print('Loading subscriptions for user ${widget.userId}');
    
    // Debug: Print all subscriptions in database
    await _debugPrintAllSubscriptions();
    
    // Debug: Print user-specific subscriptions
    await _debugPrintUserSubscriptions(widget.userId);
    
    try {
      final subscriptions = await DBHelper.getSubscriptions(widget.userId);
      print('✅ Loaded ${subscriptions.length} subscriptions for UI');
      
      setState(() {
        _subscriptions = subscriptions;
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error loading subscriptions: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Debug method to check all subscriptions in database
  Future<void> _debugPrintAllSubscriptions() async {
    try {
      final db = await DBHelper.database;
      final List<Map<String, dynamic>> allSubs = await db.query('subscriptions');
      print('=== ALL SUBSCRIPTIONS IN DATABASE ===');
      print('Total subscriptions: ${allSubs.length}');
      for (var sub in allSubs) {
        print('ID: ${sub['id']}, UserID: ${sub['user_id']}, Name: ${sub['name']}, Price: ${sub['price']}');
      }
      print('=== END ALL SUBSCRIPTIONS ===');
    } catch (e) {
      print('Error debugging all subscriptions: $e');
    }
  }

  // Debug method to check subscriptions for specific user
  Future<void> _debugPrintUserSubscriptions(int userId) async {
    try {
      final db = await DBHelper.database;
      final List<Map<String, dynamic>> userSubs = await db.query(
        'subscriptions',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      print('=== USER $userId SUBSCRIPTIONS ===');
      print('Total subscriptions for user: ${userSubs.length}');
      for (var sub in userSubs) {
        print('ID: ${sub['id']}, Name: ${sub['name']}, Price: ${sub['price']}, Expiry: ${sub['expiry_date']}');
      }
      print('=== END USER SUBSCRIPTIONS ===');
    } catch (e) {
      print('Error debugging user subscriptions: $e');
    }
  }

  void _refreshSubscriptions() {
    print('🔄 Refreshing subscription list...');
    setState(() {
      _isLoading = true;
    });
    _loadSubscriptionsWithDebug();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Subscriptions'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _refreshSubscriptions,
          ),
          // Debug button
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: _debugDatabase,
            tooltip: 'Debug Database',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _subscriptions.isEmpty
              ? _buildEmptyState()
              : _buildSubscriptionList(),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          print('➕ Navigating to Add Subscription screen...');
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddSubscriptionScreen(userId: widget.userId),
            ),
          );
          
          // Refresh when returning from add screen if subscription was added
          if (result == true) {
            print('↩️ Subscription added, refreshing list...');
            _refreshSubscriptions();
          }
        },
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _debugDatabase() async {
    print('🐛 DEBUG: Manual database check');
    await _debugPrintAllSubscriptions();
    await _debugPrintUserSubscriptions(widget.userId);
    
    // Show debug info in snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Debug: User ${widget.userId} has ${_subscriptions.length} subscriptions'),
        duration: Duration(seconds: 3),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.subscriptions, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No subscriptions yet',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Tap the + button to add your first subscription',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: _debugDatabase,
            child: Text('Debug Database'),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionList() {
    return RefreshIndicator(
      onRefresh: () async {
        _refreshSubscriptions();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _subscriptions.length,
        itemBuilder: (context, index) {
          final subscription = _subscriptions[index];
          return _buildSubscriptionCard(subscription);
        },
      ),
    );
  }

  Widget _buildSubscriptionCard(Map<String, dynamic> subscription) {
    final expiryDate = subscription['expiry_date'] is DateTime 
        ? subscription['expiry_date'] as DateTime
        : DateTime.parse(subscription['expiry_date'] as String);
    
    final daysUntilExpiry = expiryDate.difference(DateTime.now()).inDays;
    final isExpiringSoon = daysUntilExpiry <= 7;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    subscription['name'] ?? 'Unknown',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(subscription['category']),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    subscription['category'] ?? 'Other',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.attach_money, size: 16, color: Colors.green.shade700),
                SizedBox(width: 4),
                Text(
                  '₹${subscription['price']}',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                SizedBox(width: 16),
                Icon(Icons.calendar_today, size: 16, color: Colors.blue.shade700),
                SizedBox(width: 4),
                Text(
                  subscription['cycle'] ?? 'Monthly',
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.payment, size: 16, color: Colors.purple.shade700),
                SizedBox(width: 4),
                Text(
                  subscription['payment_method'] ?? 'Credit Card',
                  style: TextStyle(fontSize: 14),
                ),
                Spacer(),
                Icon(
                  Icons.notifications,
                  size: 16,
                  color: isExpiringSoon ? Colors.red : Colors.grey,
                ),
                SizedBox(width: 4),
                Text(
                  isExpiringSoon ? 'Expires in $daysUntilExpiry days!' : 'Expires in $daysUntilExpiry days',
                  style: TextStyle(
                    fontSize: 14,
                    color: isExpiringSoon ? Colors.red : Colors.grey,
                    fontWeight: isExpiringSoon ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
            if (subscription['notes'] != null && subscription['notes'].toString().isNotEmpty) ...[
              SizedBox(height: 8),
              Text(
                'Notes: ${subscription['notes']}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            // Add action buttons
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _editSubscription(subscription),
                    icon: Icon(Icons.edit, size: 16),
                    label: Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _deleteSubscription(subscription),
                    icon: Icon(Icons.delete, size: 16, color: Colors.red),
                    label: Text('Delete', style: TextStyle(color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: BorderSide(color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Entertainment': return Colors.purple;
      case 'Productivity': return Colors.blue;
      case 'Utilities': return Colors.orange;
      case 'Health & Fitness': return Colors.green;
      case 'Education': return Colors.red;
      case 'Food & Dining': return Colors.brown;
      case 'Shopping': return Colors.pink;
      case 'Travel': return Colors.teal;
      case 'Finance': return Colors.amber;
      default: return Colors.grey;
    }
  }

  // Add subscription methods
  void _editSubscription(Map<String, dynamic> subscription) {
    print('Editing subscription: ${subscription['name']}');
    // TODO: Implement edit functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Edit functionality coming soon!'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _deleteSubscription(Map<String, dynamic> subscription) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Subscription'),
        content: Text('Are you sure you want to delete "${subscription['name']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await DBHelper.deleteSubscription(subscription['id']);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Subscription deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
        _refreshSubscriptions();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete subscription: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Add this method to calculate total monthly cost
  Future<void> _showTotalMonthlyCost() async {
    try {
      final totalCost = await DBHelper.getTotalMonthlyCost(widget.userId);
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Monthly Subscription Cost'),
          content: Text(
            'Total monthly cost: ₹$totalCost',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error calculating monthly cost: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Add this method to show expiring subscriptions
  Future<void> _showExpiringSubscriptions() async {
    try {
      final expiringSubs = await DBHelper.getExpiringSubscriptions(widget.userId, 7);
      if (expiringSubs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No subscriptions expiring in the next 7 days'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Expiring Soon (Next 7 Days)'),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: expiringSubs.length,
                itemBuilder: (context, index) {
                  final sub = expiringSubs[index];
                  final expiryDate = sub['expiry_date'] is DateTime 
                      ? sub['expiry_date'] as DateTime
                      : DateTime.parse(sub['expiry_date'] as String);
                  final daysUntilExpiry = expiryDate.difference(DateTime.now()).inDays;
                  
                  return ListTile(
                    leading: Icon(Icons.warning, color: Colors.orange),
                    title: Text(sub['name']),
                    subtitle: Text('Expires in $daysUntilExpiry days'),
                    trailing: Text('₹${sub['price']}'),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Close'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading expiring subscriptions: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}