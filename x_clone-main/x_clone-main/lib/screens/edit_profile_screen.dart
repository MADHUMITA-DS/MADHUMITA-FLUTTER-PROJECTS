import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _displayNameController = TextEditingController();
  final _bioController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  
  bool _isLoading = false;
  XFile? _selectedProfileImage;
  XFile? _selectedCoverImage;
  String? _currentProfileImageUrl;
  String? _currentCoverImageUrl;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      _displayNameController.text = user.displayName;
      _bioController.text = user.bio ?? '';
      _currentProfileImageUrl = user.profileImageUrl;
      _currentCoverImageUrl = user.coverImageUrl;
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit profile',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.all(8),
            child: ElevatedButton(
              onPressed: _isLoading ? null : _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: _isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text('Save'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Cover Image Section
            GestureDetector(
              onTap: _pickCoverImage,
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey.shade800,
                  image: _getCoverImageDecoration(),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.3),
                      ),
                    ),
                    Icon(Icons.camera_alt, color: Colors.white, size: 30),
                  ],
                ),
              ),
            ),
            // Profile Picture Section
            Transform.translate(
              offset: Offset(0, -40),
              child: GestureDetector(
                onTap: _pickProfileImage,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.grey.shade300,
                      backgroundImage: _getProfileImageProvider(),
                      child: _selectedProfileImage == null &&
                              _currentProfileImageUrl == null
                          ? Icon(Icons.person, size: 40, color: Colors.grey.shade600)
                          : null,
                    ),
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withValues(alpha: 0.3),
                      ),
                      child: Icon(Icons.camera_alt, color: Colors.white, size: 24),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _displayNameController,
                    decoration: InputDecoration(
                      labelText: 'Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    controller: _bioController,
                    maxLines: 4,
                    maxLength: 160,
                    decoration: InputDecoration(
                      labelText: 'Bio',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickProfileImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _selectedProfileImage = image;
        });
      }
    } catch (e) {
      _showError('Failed to pick image: $e');
    }
  }

  Future<void> _pickCoverImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1500,
        maxHeight: 500,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _selectedCoverImage = image;
        });
      }
    } catch (e) {
      _showError('Failed to pick image: $e');
    }
  }

  ImageProvider? _getProfileImageProvider() {
    if (_selectedProfileImage != null) {
      return FileImage(File(_selectedProfileImage!.path));
    } else if (_currentProfileImageUrl != null) {
      return NetworkImage(_currentProfileImageUrl!);
    }
    return null;
  }

  DecorationImage? _getCoverImageDecoration() {
    ImageProvider? imageProvider;
    
    if (_selectedCoverImage != null) {
      imageProvider = FileImage(File(_selectedCoverImage!.path));
    } else if (_currentCoverImageUrl != null) {
      imageProvider = NetworkImage(_currentCoverImageUrl!);
    }
    
    return imageProvider != null
        ? DecorationImage(image: imageProvider, fit: BoxFit.cover)
        : null;
  }

  Future<String?> _uploadImage(XFile image, String path) async {
    try {
      final ref = FirebaseStorage.instance.ref().child(path);
      final uploadTask = await ref.putFile(File(image.path));
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      debugPrint('Upload error: $e');
      return null;
    }
  }

  Future<void> _saveProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      final userId = authProvider.currentUser?.id;
      
      if (userId == null) throw Exception('User not found');

      String? profileImageUrl = _currentProfileImageUrl;
      String? coverImageUrl = _currentCoverImageUrl;

      // Upload profile image if selected
      if (_selectedProfileImage != null) {
        final url = await _uploadImage(
          _selectedProfileImage!,
          'users/$userId/profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        if (url != null) profileImageUrl = url;
      }

      // Upload cover image if selected
      if (_selectedCoverImage != null) {
        final url = await _uploadImage(
          _selectedCoverImage!,
          'users/$userId/cover_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        if (url != null) coverImageUrl = url;
      }

      // Update profile
      await authProvider.updateProfile(
        displayName: _displayNameController.text,
        bio: _bioController.text,
        profileImageUrl: profileImageUrl,
        coverImageUrl: coverImageUrl,
      );
      
      if (!mounted) return;
      
      navigator.pop();
      messenger.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Profile updated successfully'),
              ],
            ),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
      );
    } catch (e) {
      _showError('Failed to update profile: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
