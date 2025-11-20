import 'package:flutter/material.dart';

class LayerManager extends StatelessWidget {
  const LayerManager({super.key});

  @override
  Widget build(BuildContext context) {
    // UI for showing and toggling layer order and visibility
    return Drawer(
      child: ListView(
        children: [
          ListTile(title: Text('Background')), // Add layer controls
          ListTile(title: Text('Doodle Canvas')),
          ListTile(title: Text('Text & Stickers')),
        ],
      ),
    );
  }
}
