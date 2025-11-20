// screens/add_subscription_screen.dart
// ignore_for_file: avoid_print, use_build_context_synchronously

import 'package:flutter/material.dart';
import '../backend/db_helper.dart';

class AddSubscriptionScreen extends StatefulWidget {
  final int userId;

  const AddSubscriptionScreen({Key? key, required this.userId}) : super(key: key);

  @override
  _AddSubscriptionScreenState createState() => _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState extends State<AddSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedBillingCycle = 'Monthly';
  String _selectedCategory = 'Entertainment';
  String _selectedPaymentMethod = 'Credit Card';
  DateTime _selectedStartDate = DateTime.now();
  DateTime _selectedExpiryDate = DateTime.now().add(const Duration(days: 30));
  int _selectedReminderDays = 2;

  bool _isLoading = false;

  // Billing cycles
  final List<String> _billingCycles = [
    'Daily',
    'Weekly',
    'Monthly',
    'Yearly'
  ];

  // Categories
  final List<String> _categories = [
    'Entertainment',
    'Productivity',
    'Utilities',
    'Health & Fitness',
    'Education',
    'Food & Dining',
    'Shopping',
    'Travel',
    'Finance',
    'Other'
  ];

  // Payment Methods
  final List<String> _paymentMethods = [
    'Credit Card',
    'Debit Card',
    'UPI',
    'PayPal',
    'Bank Transfer',
    'Cash',
    'Digital Wallet',
    'Other'
  ];

  // Reminder days options
  final List<Map<String, dynamic>> _reminderDays = [
    {'value': 0, 'label': 'On due date'},
    {'value': 1, 'label': '1 day before'},
    {'value': 2, 'label': '2 days before'},
    {'value': 3, 'label': '3 days before'},
    {'value': 5, 'label': '5 days before'},
    {'value': 7, 'label': '7 days before'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Subscription'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _confirmExit(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subscription Name
                    _buildTextField(
                      controller: _nameController,
                      label: 'Subscription Name',
                      hint: 'Netflix, Spotify, etc.',
                      icon: Icons.subscriptions,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter subscription name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Price
                    _buildTextField(
                      controller: _priceController,
                      label: 'Price (₹)',
                      hint: '0.00',
                      icon: Icons.attach_money,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter price';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Billing Cycle Dropdown
                    _buildDropdown(
                      label: 'Billing Cycle',
                      value: _selectedBillingCycle,
                      items: _billingCycles,
                      icon: Icons.calendar_today,
                      onChanged: (value) {
                        setState(() {
                          _selectedBillingCycle = value!;
                          _updateExpiryDate();
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Category Dropdown
                    _buildDropdown(
                      label: 'Category',
                      value: _selectedCategory,
                      items: _categories,
                      icon: Icons.category,
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Payment Method Dropdown
                    _buildDropdown(
                      label: 'Payment Method',
                      value: _selectedPaymentMethod,
                      items: _paymentMethods,
                      icon: Icons.payment,
                      onChanged: (value) {
                        setState(() {
                          _selectedPaymentMethod = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Start Date Picker
                    _buildDatePicker(
                      label: 'Start Date',
                      selectedDate: _selectedStartDate,
                      onDateSelected: (date) {
                        setState(() {
                          _selectedStartDate = date;
                          _updateExpiryDate();
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Expiry Date Picker
                    _buildDatePicker(
                      label: 'Next Billing Date',
                      selectedDate: _selectedExpiryDate,
                      onDateSelected: (date) {
                        setState(() {
                          _selectedExpiryDate = date;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Reminder Days Dropdown
                    _buildReminderDropdown(),
                    const SizedBox(height: 16),

                    // Notes Field
                    _buildTextField(
                      controller: _notesController,
                      label: 'Notes (Optional)',
                      hint: 'Any additional information...',
                      icon: Icons.note,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),

                    // Add Subscription Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveSubscription,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text(
                                'ADD SUBSCRIPTION',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: validator,
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required IconData icon,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade400),
            color: Colors.grey.shade50,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButton<String>(
              value: value,
              icon: const Icon(Icons.arrow_drop_down),
              iconSize: 24,
              elevation: 16,
              style: const TextStyle(color: Colors.black, fontSize: 16),
              underline: const SizedBox(),
              isExpanded: true,
              onChanged: onChanged,
              items: items.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Row(
                    children: [
                      Icon(
                        _getIconForItem(label, value),
                        size: 20,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 12),
                      Text(value),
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

  Widget _buildReminderDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Remind Before',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade400),
            color: Colors.grey.shade50,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButton<int>(
              value: _selectedReminderDays,
              icon: const Icon(Icons.arrow_drop_down),
              iconSize: 24,
              elevation: 16,
              style: const TextStyle(color: Colors.black, fontSize: 16),
              underline: const SizedBox(),
              isExpanded: true,
              onChanged: (int? value) {
                setState(() {
                  _selectedReminderDays = value!;
                });
              },
              items: _reminderDays.map<DropdownMenuItem<int>>((Map<String, dynamic> item) {
                return DropdownMenuItem<int>(
                  value: item['value'],
                  child: Row(
                    children: [
                      Icon(
                        Icons.notifications,
                        size: 20,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 12),
                      Text(item['label']),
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

  Widget _buildDatePicker({
    required String label,
    required DateTime selectedDate,
    required Function(DateTime) onDateSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade400),
            color: Colors.grey.shade50,
          ),
          child: ListTile(
            leading: Icon(
              Icons.calendar_today,
              color: Colors.grey.shade600,
            ),
            title: Text(
              '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
              style: const TextStyle(fontSize: 16),
            ),
            trailing: const Icon(Icons.arrow_drop_down),
            onTap: () => _selectDate(context, onDateSelected, selectedDate),
          ),
        ),
      ],
    );
  }

  IconData _getIconForItem(String label, String value) {
    if (label == 'Payment Method') {
      switch (value) {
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
    } else if (label == 'Billing Cycle') {
      return Icons.calendar_today;
    } else if (label == 'Category') {
      return Icons.category;
    }
    return Icons.category;
  }

  void _updateExpiryDate() {
    setState(() {
      switch (_selectedBillingCycle) {
        case 'Daily':
          _selectedExpiryDate = _selectedStartDate.add(const Duration(days: 1));
          break;
        case 'Weekly':
          _selectedExpiryDate = _selectedStartDate.add(const Duration(days: 7));
          break;
        case 'Monthly':
          _selectedExpiryDate = _selectedStartDate.add(const Duration(days: 30));
          break;
        case 'Yearly':
          _selectedExpiryDate = _selectedStartDate.add(const Duration(days: 365));
          break;
        default:
          _selectedExpiryDate = _selectedStartDate.add(const Duration(days: 30));
      }
    });
  }

  Future<void> _selectDate(BuildContext context, Function(DateTime) onDateSelected, DateTime initialDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      onDateSelected(picked);
    }
  }

  // FIXED: Improved save subscription method with proper navigation
  // FIXED: Improved save subscription method with proper navigation and success message
void _saveSubscription() async {
  print('=== SAVING SUBSCRIPTION ===');
  
  if (!_formKey.currentState!.validate()) {
    print('Form validation failed');
    return;
  }

  setState(() {
    _isLoading = true;
  });

  try {
    final subscriptionData = {
      'user_id': widget.userId,
      'name': _nameController.text.trim(),
      'price': double.parse(_priceController.text),
      'cycle': _selectedBillingCycle,
      'category': _selectedCategory,
      'payment_method': _selectedPaymentMethod,
      'start_date': _selectedStartDate.toIso8601String(),
      'expiry_date': _selectedExpiryDate.toIso8601String(),
      'reminder_days': _selectedReminderDays,
      'notes': _notesController.text.trim(),
      'created_at': DateTime.now().toIso8601String(),
      'is_active': 1,
    };

    print('Subscription data: $subscriptionData');

    final subscriptionId = await DBHelper.insertSubscription(subscriptionData);
    
    print('Subscription saved with ID: $subscriptionId');
    
    // Show success message with animation
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Subscription added successfully!'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
    
    // FIXED: Navigate back to subscription list after successful addition
    await Future.delayed(Duration(milliseconds: 1500));
    
    // Navigate back to subscription list which will refresh automatically
    Navigator.pop(context, true);
    
  } catch (e) {
    print('Error adding subscription: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error, color: Colors.white),
            SizedBox(width: 8),
            Text('Failed to add subscription: $e'),
          ],
        ),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  } finally {
    setState(() {
      _isLoading = false;
    });
  }
}

  // Confirm exit if there's unsaved data
  void _confirmExit(BuildContext context) {
    if (_nameController.text.isNotEmpty || _priceController.text.isNotEmpty) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Unsaved Changes'),
            content: const Text('You have unsaved changes. Are you sure you want to leave?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Close screen
                },
                child: const Text('Leave'),
              ),
            ],
          );
        },
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}