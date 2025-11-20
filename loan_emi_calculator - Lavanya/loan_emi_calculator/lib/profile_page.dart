import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: isDark ? Colors.grey[850] : Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: isDark ? Colors.grey[700] : Colors.indigo[100],
                  child: Icon(
                    Icons.person,
                    size: 50,
                    color: isDark ? Colors.white : Colors.indigo,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  "charu",//replace actual user data
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.indigo[900],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  "charu1710@gmail.com",//actual email
                  style: TextStyle(
                    fontSize: 16,
                    color: isDark ? Colors.grey[300] : Colors.indigo[700],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                "Account Details",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.indigo[900],
                ),
              ),
              const Divider(thickness: 1),
              ListTile(
                leading: Icon(Icons.phone, color: isDark ? Colors.white : Colors.indigo),
                title: const Text("Phone"),
                subtitle: const Text("+91 9492168089")//replace with actual data
              ),
              ListTile(
                leading: Icon(Icons.location_city, color: isDark ? Colors.white : Colors.indigo),
                title: const Text("City"),
                subtitle: const Text("Vizianagaram"), // Replace with actual data
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.red[400] : Colors.red,
                  ),
                  onPressed: () {
                    Navigator.pop(context); // Go back to previous page
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text("Back"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
