import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'orders_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = FirebaseAuth.instance;
  final _dbRef = FirebaseDatabase.instance.ref();
  final _storageRef = FirebaseStorage.instance.ref();

  User? _user;
  Map<dynamic, dynamic>? _userData;
  File? _profileImage;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _user = _auth.currentUser;
    _loadUserData();
  }

  void _loadUserData() async {
    if (_user == null) return;
    final snap = await _dbRef.child('users').child(_user!.uid).get();
    if (snap.exists) {
      setState(() {
        _userData = snap.value as Map<dynamic, dynamic>;
      });
    }
  }

  Future<void> _pickProfileImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );

    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  void _logout() async {
    await _auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/');
  }

  Future<void> _editProfile() async {
    final nameController = TextEditingController(
      text: _userData?['name'] ?? '',
    );
    final phoneController = TextEditingController(
      text: _userData?['phone'] ?? '',
    );
    final emailController = TextEditingController(text: _user!.email ?? '');
    final passwordController = TextEditingController();
    final currentPassController = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialog) {
            return AlertDialog(
              title: const Text('Edit Profile'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: _pickProfileImage,
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.teal[100],
                        backgroundImage: _profileImage != null
                            ? FileImage(_profileImage!)
                            : null,
                        child: _profileImage == null
                            ? const Icon(Icons.camera_alt, size: 40)
                            : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                    TextField(
                      controller: phoneController,
                      decoration: const InputDecoration(labelText: 'Phone'),
                    ),
                    TextField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    TextField(
                      controller: currentPassController,
                      decoration: const InputDecoration(
                        labelText:
                            'Current Password (for email/password change)',
                      ),
                      obscureText: true,
                    ),
                    TextField(
                      controller: passwordController,
                      decoration: const InputDecoration(
                        labelText: 'New Password',
                      ),
                      obscureText: true,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      setStateDialog(() => _isLoading = true);

                      // Reauthenticate if changing email/password
                      if (currentPassController.text.isNotEmpty) {
                        final cred = EmailAuthProvider.credential(
                          email: _user!.email!,
                          password: currentPassController.text,
                        );
                        await _user!.reauthenticateWithCredential(cred);
                      }

                      // Upload profile image if selected
                      String? imageUrl;
                      if (_profileImage != null) {
                        final imgRef = _storageRef.child(
                          'profile_images/${_user!.uid}.jpg',
                        );
                        await imgRef.putFile(_profileImage!);
                        imageUrl = await imgRef.getDownloadURL();
                      }

                      // Update database
                      final newData = {
                        'name': nameController.text.trim(),
                        'phone': phoneController.text.trim(),
                        'email': emailController.text.trim(),
                        'isAdmin': _userData?['isAdmin'] ?? false,
                        if (imageUrl != null) 'profileImage': imageUrl,
                      };
                      await _dbRef
                          .child('users')
                          .child(_user!.uid)
                          .update(newData);

                      // Update FirebaseAuth email/password
                      if (emailController.text.trim() != _user!.email) {
                        await _user!.updateEmail(emailController.text.trim());
                      }
                      if (passwordController.text.isNotEmpty) {
                        await _user!.updatePassword(passwordController.text);
                      }

                      setState(() {
                        _userData = newData;
                        _isLoading = false;
                      });

                      if (mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Profile updated')),
                        );
                      }
                    } catch (e) {
                      setStateDialog(() => _isLoading = false);
                      String message = 'An error occurred';
                      if (e is FirebaseAuthException) {
                        message = e.message ?? message;
                      }
                      if (mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(message)));
                      }
                    }
                  },
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return const Scaffold(body: Center(child: Text('No user logged in')));
    }

    final email = _user!.email ?? 'No Email';
    final name = _userData?['name'] ?? email.split('@')[0];
    final phone = _userData?['phone'] ?? 'Not set';
    final imageUrl = _userData?['profileImage'] as String?;
    final isAdmin = _userData?['isAdmin'] ?? false;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text('Profile'),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: _editProfile),
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.teal[100],
                    backgroundImage: imageUrl != null
                        ? NetworkImage(imageUrl)
                        : null,
                    child: imageUrl == null
                        ? const Icon(Icons.person, size: 50)
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    email,
                    style: const TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                  Text('Phone: $phone', style: const TextStyle(fontSize: 14)),
                  Text(
                    'UID: ${_user!.uid}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  if (isAdmin)
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Admin',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const OrdersScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.shopping_bag),
                label: const Text("View My Orders"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
