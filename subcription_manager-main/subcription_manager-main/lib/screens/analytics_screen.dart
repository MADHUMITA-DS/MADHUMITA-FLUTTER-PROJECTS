import 'package:flutter/material.dart';
import '../backend/db_helper.dart';

class AnalyticsScreen extends StatefulWidget {
  final int userId;

  const AnalyticsScreen({Key? key, required this.userId}) : super(key: key);

  @override
  _AnalyticsScreenState createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  List<Map<String, dynamic>> _subscriptions = [];
  Map<String, dynamic> _paymentStats = {};
  double _totalMonthlyCost = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    print('=== ANALYTICS SCREEN INIT ===');
    print('User ID: ${widget.userId}');
    _loadAnalyticsData();
  }

  Future<void> _loadAnalyticsData() async {
    print('Loading analytics data...');
    try {
      final subscriptions = await DBHelper.getSubscriptions(widget.userId);
      final paymentStats = await DBHelper.getPaymentMethodStats(widget.userId);
      final totalCost = await DBHelper.getTotalMonthlyCost(widget.userId);

      print('Loaded ${subscriptions.length} subscriptions for analytics');
      print('Payment stats: $paymentStats');
      print('Total cost: $totalCost');

      setState(() {
        _subscriptions = subscriptions;
        _paymentStats = paymentStats;
        _totalMonthlyCost = totalCost;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading analytics data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAnalyticsData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _subscriptions.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.analytics, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No data to analyze',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Add some subscriptions to see analytics',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Total Cost Card
                      _buildTotalCostCard(),
                      const SizedBox(height: 20),

                      // Payment Methods Breakdown
                      _buildPaymentMethodsSection(),
                      const SizedBox(height: 20),

                      // Category Breakdown
                      _buildCategoryBreakdown(),
                      const SizedBox(height: 20),

                      // Subscription Count
                      _buildSubscriptionCountCard(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildTotalCostCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Total Monthly Cost',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '₹${_totalMonthlyCost.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Across ${_subscriptions.length} subscriptions',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodsSection() {
    final totals = _paymentStats['totals'] as Map<String, double>? ?? {};
    final counts = _paymentStats['counts'] as Map<String, int>? ?? {};

    if (totals.isEmpty) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Payment Methods',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: totals.entries.map((entry) {
                final count = counts[entry.key] ?? 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Icon(
                        _getPaymentMethodIcon(entry.key),
                        color: Colors.blue.shade700,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(entry.key),
                      ),
                      Text(
                        '₹${entry.value.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '($count)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryBreakdown() {
    final categoryTotals = <String, double>{};
    final categoryCounts = <String, int>{};

    for (final subscription in _subscriptions) {
      final category = subscription['category'] as String? ?? 'Other';
      final price = subscription['price'] as double;
      
      categoryTotals.update(category, (value) => value + price, ifAbsent: () => price);
      categoryCounts.update(category, (value) => value + 1, ifAbsent: () => 1);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Categories',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: categoryTotals.entries.map((entry) {
                final count = categoryCounts[entry.key] ?? 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Icon(
                        _getCategoryIcon(entry.key),
                        color: _getCategoryColor(entry.key),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(entry.key),
                      ),
                      Text(
                        '₹${entry.value.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '($count)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubscriptionCountCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildCountItem('Total', _subscriptions.length.toString(), Icons.subscriptions),
            _buildCountItem('Monthly', _countSubscriptionsByCycle('Monthly'), Icons.calendar_today),
            _buildCountItem('Yearly', _countSubscriptionsByCycle('Yearly'), Icons.event_note),
          ],
        ),
      ),
    );
  }

  Widget _buildCountItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue.shade700, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  String _countSubscriptionsByCycle(String cycle) {
    return _subscriptions.where((sub) => sub['cycle'] == cycle).length.toString();
  }

  IconData _getPaymentMethodIcon(String method) {
    switch (method) {
      case 'Credit Card':
        return Icons.credit_card;
      case 'Debit Card':
        return Icons.credit_score;
      case 'UPI':
        return Icons.payment;
      case 'PayPal':
        return Icons.account_balance_wallet;
      case 'Bank Transfer':
        return Icons.account_balance;
      case 'Cash':
        return Icons.money;
      case 'Digital Wallet':
        return Icons.wallet;
      default:
        return Icons.payment;
    }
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

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Entertainment':
        return Colors.purple;
      case 'Productivity':
        return Colors.blue;
      case 'Utilities':
        return Colors.orange;
      case 'Health & Fitness':
        return Colors.green;
      case 'Education':
        return Colors.red;
      case 'Food & Dining':
        return Colors.brown;
      case 'Shopping':
        return Colors.pink;
      case 'Travel':
        return Colors.teal;
      case 'Finance':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }
}