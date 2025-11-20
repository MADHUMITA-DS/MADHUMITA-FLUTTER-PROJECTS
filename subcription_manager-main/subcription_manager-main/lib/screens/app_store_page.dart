import 'package:flutter/material.dart';
import 'default_apps.dart';

class AppStorePage extends StatelessWidget {
  const AppStorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("App Store")),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // 2 apps per row
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: defaultApps.length,
        itemBuilder: (context, index) {
          final app = defaultApps[index];
          return GestureDetector(
            onTap: () {
              Navigator.pop(context, app); // send selected app back
            },
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(app.iconPath, height: 60),
                  const SizedBox(height: 10),
                  Text(
                    app.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
