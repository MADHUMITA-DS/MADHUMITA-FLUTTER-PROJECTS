// lib/screens/edit_profile_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  final String currentName;
  final String? currentTheme;
  final String? currentAvatar;
  final String? customImage;

  const EditProfileScreen({
    super.key,
    required this.currentName,
    this.currentTheme,
    this.currentAvatar,
    this.customImage,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  String? _selectedTheme;
  String? _selectedAvatar;
  File? _customImageFile;

  final List<Color> themeColors = [
    Colors.blue,
    Colors.green,
    Colors.amber,
    Colors.pink,
    Colors.deepPurple,
    Colors.orange,
  ];

  final List<String> avatars = [
    "🐱", "🐶", "🦊", "🐼", "🐧", "🦄", "🐸", "🐯"
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _selectedTheme = widget.currentTheme;
    _selectedAvatar = widget.currentAvatar;
    if (widget.customImage != null) {
      _customImageFile = File(widget.customImage!);
    }
  }

  Future<void> _pickCustomImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _customImageFile = File(picked.path);
        _selectedAvatar = null; // override emoji avatar
      });
    }
  }

  Future<void> _saveProfile() async {
    await AuthService.setUsername(_nameController.text.trim());
    if (_selectedTheme != null) {
      await AuthService.setThemeColor(_selectedTheme!);
    }
    if (_customImageFile != null) {
      await AuthService.setCustomImage(_customImageFile!.path);
    } else if (_selectedAvatar != null) {
      await AuthService.setAvatar(_selectedAvatar!);
    }
    if (!mounted) return;
    Navigator.pop(context, true); // return to Dashboard
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Username",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            const Text("Pick a theme color"),
            Wrap(
              spacing: 8,
              children: themeColors.map((c) {
                final hex = c.value.toRadixString(16);
                return GestureDetector(
                  onTap: () => setState(() => _selectedTheme = hex),
                  child: CircleAvatar(
                    backgroundColor: c,
                    radius: 25,
                    child: _selectedTheme == hex
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),
            const Text("Pick an avatar"),
            Wrap(
              spacing: 8,
              children: avatars.map((emoji) {
                return GestureDetector(
                  onTap: () => setState(() {
                    _selectedAvatar = emoji;
                    _customImageFile = null; // override custom image
                  }),
                  child: CircleAvatar(
                    radius: 30,
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _pickCustomImage,
              icon: const Icon(Icons.image),
              label: const Text("Upload Custom Image"),
            ),

            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _saveProfile,
              child: const Text("Save Changes"),
            ),
          ],
        ),
      ),
    );
  }
}
