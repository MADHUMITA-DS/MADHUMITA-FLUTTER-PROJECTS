import 'package:flutter/material.dart';
import 'db_helper.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  Map<String, dynamic>? currentUser;
  late AnimationController _buttonController;

  @override
  void initState() {
    super.initState();
    _loadUser();

    _buttonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 0.05,
    );
  }

  @override
  void dispose() {
    _buttonController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final db = await DBHelper.initDB();
    final users = await db.query(DBHelper.tableUsers, limit: 1);

    if (users.isNotEmpty) {
      setState(() {
        currentUser = users.first;
        _usernameController.text = currentUser![DBHelper.colUsername] ?? "";
        _emailController.text = currentUser![DBHelper.colEmail] ?? "";
        _passwordController.text = currentUser![DBHelper.colPassword] ?? "";
      });
    }
  }

  Future<void> _updateUser() async {
    if (currentUser == null) return;

    final updatedUser = {
      DBHelper.colUserId: currentUser![DBHelper.colUserId],
      DBHelper.colUsername: _usernameController.text,
      DBHelper.colEmail: _emailController.text,
      DBHelper.colPassword: _passwordController.text,
    };

    await DBHelper.updateUser(updatedUser);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile updated successfully!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF5F6FA);
    const cardColor = Colors.white;
    const textColor = Color(0xFF111111);
    const accentColor = Color(0xFF1E3A8A);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          "Profile",
          style: TextStyle(fontFamily: "Montserrat", color: textColor),
        ),
        iconTheme: const IconThemeData(color: textColor),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: currentUser == null
            ? const Center(child: CircularProgressIndicator(color: accentColor))
            : Column(
                children: [
                  Card(
                    color: cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          _buildTextField(
                            "Username",
                            _usernameController,
                            textColor,
                          ),
                          const SizedBox(height: 12),
                          _buildTextField("Email", _emailController, textColor),
                          const SizedBox(height: 12),
                          _buildTextField(
                            "Password",
                            _passwordController,
                            textColor,
                            obscure: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTapDown: (_) => _buttonController.forward(),
                    onTapUp: (_) => _buttonController.reverse(),
                    onTapCancel: () => _buttonController.reverse(),
                    child: AnimatedBuilder(
                      animation: _buttonController,
                      builder: (context, child) {
                        double scale = 1 - _buttonController.value;
                        return Transform.scale(scale: scale, child: child);
                      },
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _updateUser,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Save Changes",
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: "Montserrat",
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  TextField _buildTextField(
    String label,
    TextEditingController controller,
    Color color, {
    bool obscure = false,
  }) {
    const accentColor = Color(0xFF1E3A8A);
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: TextStyle(color: color, fontFamily: "Montserrat"),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey, fontFamily: "Montserrat"),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: accentColor, width: 2),
        ),
      ),
    );
  }
}
