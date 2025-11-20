// screens/home_screen.dart
import 'package:flutter/material.dart';
import '../backend/db_helper.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final int userId;
  final String name;

  const HomeScreen({
    Key? key,
    required this.userName,
    required this.userId,
    required this.name,
  }) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _subscriptions = [];
  List<Map<String, dynamic>> _expiringSubscriptions = [];
  double _totalMonthlyCost = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final subscriptions = await DBHelper.getSubscriptions(widget.userId);
      final expiringSubscriptions = await DBHelper.getExpiringSubscriptions(widget.userId, 7);
      final totalCost = await DBHelper.getTotalMonthlyCost(widget.userId);

      if (mounted) {
        setState(() {
          _subscriptions = subscriptions;
          _expiringSubscriptions = expiringSubscriptions;
          _totalMonthlyCost = totalCost;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading home screen data: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildWelcomeSection()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: _buildQuickStats(),
                  ),
                ),
                if (_expiringSubscriptions.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: _buildExpiringSoonSection(),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: _buildRecentSubscriptionsHeader(),
                  ),
                ),
                _subscriptions.isEmpty
                    ? SliverToBoxAdapter(child: _buildEmptyState())
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return _buildSubscriptionTile(_subscriptions[index]);
                          },
                          childCount: _subscriptions.length > 5 ? 5 : _subscriptions.length,
                        ),
                      ),
              ],
            ),
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade700, Colors.blue.shade400],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back, ${widget.name}! 👋',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You have ${_subscriptions.length} active subscriptions',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'Monthly Cost',
            value: '₹${_totalMonthlyCost.toStringAsFixed(2)}',
            icon: Icons.attach_money,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            title: 'Active Subs',
            value: _subscriptions.length.toString(),
            icon: Icons.subscriptions,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            title: 'Expiring Soon',
            value: _expiringSubscriptions.length.toString(),
            icon: Icons.warning,
            color: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpiringSoonSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Expiring Soon ⏰',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ..._expiringSubscriptions.take(3).map((subscription) => 
          _buildSubscriptionTile(subscription)
        ),
      ],
    );
  }

  Widget _buildRecentSubscriptionsHeader() {
    return const Text(
      'Recent Subscriptions',
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Padding(
      padding: EdgeInsets.all(32.0),
      child: Column(
        children: [
          Icon(Icons.subscriptions, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No subscriptions yet',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Add your first subscription to get started!',
            style: TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionTile(Map<String, dynamic> subscription) {
    final expiryDate = subscription['expiry_date'] is DateTime 
        ? subscription['expiry_date'] as DateTime
        : DateTime.parse(subscription['expiry_date'] as String);
    
    final daysUntilExpiry = expiryDate.difference(DateTime.now()).inDays;
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getCategoryIcon(subscription['category']),
            color: Colors.blue.shade700,
            size: 20,
          ),
        ),
        title: Text(
          subscription['name'] ?? 'Unknown',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('₹${subscription['price']} • ${subscription['cycle']}'),
            Text(
              'Expires in $daysUntilExpiry days',
              style: TextStyle(
                color: daysUntilExpiry <= 7 ? Colors.red : Colors.grey,
                fontWeight: daysUntilExpiry <= 7 ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
        trailing: Text(
          subscription['payment_method'] ?? 'Credit Card',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Entertainment':
        return Icons.movie;
      case 'Productivity':
        return Icons.work;
      case 'Utilities':
        return Icons.build;
      case 'Health & Fitness':
        return Icons.fitness_center;
      case 'Education':
        return Icons.school;
      case 'Food & Dining':
        return Icons.restaurant;
      case 'Shopping':
        return Icons.shopping_cart;
      case 'Travel':
        return Icons.flight;
      case 'Finance':
        return Icons.attach_money;
      default:
        return Icons.category;
    }
  }
}