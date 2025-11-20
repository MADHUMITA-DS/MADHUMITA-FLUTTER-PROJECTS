import 'package:flutter/material.dart';
import 'db_helper.dart';

class AddTransactionScreen extends StatefulWidget {
  final VoidCallback? onTransactionAdded;

  const AddTransactionScreen({super.key, this.onTransactionAdded});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String _selectedType = "Income";
  String _selectedCategory = "General";
  DateTime _selectedDate = DateTime.now();

  final List<String> _categories = [
    "General",
    "Food",
    "Travel",
    "Shopping",
    "Bills",
  ];

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _buttonController;

  @override
  void initState() {
    super.initState();

    // Fade-in animation
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _fadeController.forward();

    // Button scale animation
    _buttonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      lowerBound: 0.0,
      upperBound: 0.05,
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _buttonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  void _saveTransaction() async {
    if (_formKey.currentState!.validate()) {
      await DBHelper.insertTransaction({
        DBHelper.colTitle: _descriptionController.text,
        DBHelper.colAmount: double.parse(_amountController.text),
        DBHelper.colDate: _selectedDate.toString(),
        DBHelper.colType: _selectedType,
        DBHelper.colCategory: _selectedCategory,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Transaction Saved!"),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF1E3A8A),
        ),
      );

      widget.onTransactionAdded?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFF5F6FA);
    const primaryColor = Color(0xFF1E3A8A);
    const textColor = Color(0xFF111111);
    final neutralText = Colors.grey.shade600;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          "Add Transaction",
          style: TextStyle(
            fontFamily: "Montserrat",
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        backgroundColor: backgroundColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: textColor),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                _buildTextField(
                  "Description",
                  _descriptionController,
                  neutralText,
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  "Amount",
                  _amountController,
                  neutralText,
                  isNumber: true,
                ),
                const SizedBox(height: 20),
                _buildDropdown("Type", ["Income", "Expense"], _selectedType, (
                  val,
                ) {
                  setState(() => _selectedType = val!);
                }, neutralText),
                const SizedBox(height: 20),
                _buildDropdown("Category", _categories, _selectedCategory, (
                  val,
                ) {
                  setState(() => _selectedCategory = val!);
                }, neutralText),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(
                      "Date: ${_selectedDate.toLocal()}".split(' ')[0],
                      style: TextStyle(
                        color: neutralText,
                        fontFamily: "Montserrat",
                      ),
                    ),
                    const SizedBox(width: 20),
                    ElevatedButton(
                      onPressed: _pickDate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Pick Date",
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: "Montserrat",
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                GestureDetector(
                  onTapDown: (_) => _buttonController.forward(),
                  onTapUp: (_) => _buttonController.reverse(),
                  onTapCancel: () => _buttonController.reverse(),
                  onTap: _saveTransaction,
                  child: AnimatedBuilder(
                    animation: _buttonController,
                    builder: (context, child) {
                      double scale = 1 - _buttonController.value;
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: Material(
                      borderRadius: BorderRadius.circular(12),
                      color: primaryColor,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        splashColor: Colors.white.withOpacity(0.2),
                        onTap: _saveTransaction,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          alignment: Alignment.center,
                          child: const Text(
                            "Save Transaction",
                            style: TextStyle(
                              fontFamily: "Montserrat",
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    Color labelColor, {
    bool isNumber = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(
        color: Color(0xFF111111),
        fontFamily: "Montserrat",
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        labelText: label,
        labelStyle: TextStyle(color: labelColor, fontFamily: "Montserrat"),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: labelColor),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF1E3A8A), width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (val) => val == null || val.isEmpty ? "Enter $label" : null,
    );
  }

  Widget _buildDropdown(
    String label,
    List<String> items,
    String currentValue,
    ValueChanged<String?> onChanged,
    Color labelColor,
  ) {
    return DropdownButtonFormField<String>(
      value: currentValue,
      items: items
          .map(
            (e) => DropdownMenuItem(
              value: e,
              child: Text(e, style: const TextStyle(fontFamily: "Montserrat")),
            ),
          )
          .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: labelColor, fontFamily: "Montserrat"),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: labelColor),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF1E3A8A), width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
