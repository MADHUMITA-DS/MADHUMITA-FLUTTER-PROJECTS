import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key});

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  int _currentFilterIndex = 0;
  double _filterIntensity = 1.0;
  String _caption = '';
  final TextEditingController _captionController = TextEditingController();

  // Filter presets (simulated with colors)
  final List<Map<String, dynamic>> filters = [
    {'name': 'Original', 'color': Colors.transparent},
    {'name': 'Clarendon', 'color': Colors.blue.withOpacity(0.1)},
    {'name': 'Juno', 'color': Colors.orange.withOpacity(0.1)},
    {'name': 'Lark', 'color': Colors.yellow.withOpacity(0.1)},
    {'name': 'Gingham', 'color': Colors.pink.withOpacity(0.1)},
    {'name': 'Moon', 'color': Colors.purple.withOpacity(0.1)},
    {'name': 'Ludwig', 'color': Colors.green.withOpacity(0.1)},
  ];

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 90,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick image: $e');
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _sharePost() {
    if (_selectedImage == null) {
      _showErrorSnackBar('Please select an image first');
      return;
    }

    // Simulate posting
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Post shared successfully!'),
        backgroundColor: Colors.green,
      ),
    );

    // Navigate back after delay
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context);
    });
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _currentFilterIndex = 0;
      _filterIntensity = 1.0;
      _caption = '';
      _captionController.clear();
    });
  }

  // Handle back button press
  Future<bool> _onWillPop() async {
    if (_selectedImage != null) {
      // Show confirmation dialog if user has selected an image
      final shouldPop = await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Discard Post?'),
          content: const Text('Are you sure you want to discard this post?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Discard'),
            ),
          ],
        ),
      );
      return shouldPop ?? false;
    }
    return true;
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () {
              if (_selectedImage != null) {
                // Show confirmation dialog
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Discard Post?'),
                    content: const Text(
                        'Are you sure you want to discard this post?'),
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
                        child: const Text('Discard'),
                      ),
                    ],
                  ),
                );
              } else {
                Navigator.pop(context);
              }
            },
          ),
          title: const Text(
            'New Post',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          actions: [
            if (_selectedImage != null)
              TextButton(
                onPressed: _sharePost,
                child: const Text(
                  'Share',
                  style: TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
          ],
        ),
        body:
            _selectedImage == null ? _buildImagePicker() : _buildImageEditor(),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.photo_library,
            size: 80,
            color: Colors.grey.shade600,
          ),
          const SizedBox(height: 20),
          const Text(
            'Share Photos',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Select photos from your gallery or take a new one',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: _showImageSourceDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: const Text(
              'Select Photos',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageEditor() {
    return Column(
      children: [
        // Image Preview with Filter
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey.shade900,
            ),
            child: Stack(
              children: [
                // Image with filter overlay
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: FileImage(_selectedImage!),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                // Filter overlay
                if (_currentFilterIndex > 0)
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: filters[_currentFilterIndex]['color']
                          .withOpacity(_filterIntensity * 0.3),
                    ),
                  ),
                // Remove button
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    backgroundColor: Colors.black54,
                    radius: 18,
                    child: IconButton(
                      icon: const Icon(Icons.close,
                          size: 18, color: Colors.white),
                      onPressed: _removeImage,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Filters
        SizedBox(
          height: 100,
          child: Column(
            children: [
              // Filter intensity slider
              if (_currentFilterIndex > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const Text(
                        'Intensity:',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      Expanded(
                        child: Slider(
                          value: _filterIntensity,
                          min: 0.1,
                          max: 1.0,
                          onChanged: (value) {
                            setState(() {
                              _filterIntensity = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              // Filter options
              Expanded(
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filters.length,
                  itemBuilder: (context, index) {
                    return _buildFilterOption(filters[index], index);
                  },
                ),
              ),
            ],
          ),
        ),
        // Caption Input
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.black,
          child: TextField(
            controller: _captionController,
            onChanged: (value) {
              setState(() {
                _caption = value;
              });
            },
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Write a caption...',
              hintStyle: const TextStyle(color: Colors.grey),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade700),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade700),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.blue),
              ),
              suffixIcon: _caption.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () {
                        setState(() {
                          _caption = '';
                          _captionController.clear();
                        });
                      },
                    )
                  : null,
            ),
            maxLines: 3,
          ),
        ),
        // Additional Options
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Colors.black,
          child: Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Colors.white),
              const SizedBox(width: 12),
              const Text(
                'Add Location',
                style: TextStyle(color: Colors.white),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios,
                    size: 16, color: Colors.grey),
                onPressed: () {
                  // Add location functionality
                },
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Colors.black,
          child: Row(
            children: [
              const Icon(Icons.people_outline, color: Colors.white),
              const SizedBox(width: 12),
              const Text(
                'Tag People',
                style: TextStyle(color: Colors.white),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios,
                    size: 16, color: Colors.grey),
                onPressed: () {
                  // Tag people functionality
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterOption(Map<String, dynamic> filter, int index) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentFilterIndex = index;
          _filterIntensity = 1.0;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            // Filter preview
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _currentFilterIndex == index
                      ? Colors.blue
                      : Colors.transparent,
                  width: 2,
                ),
                image: _selectedImage != null
                    ? DecorationImage(
                        image: FileImage(_selectedImage!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: filter['color'].withOpacity(0.3),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              filter['name'],
              style: TextStyle(
                color:
                    _currentFilterIndex == index ? Colors.blue : Colors.white,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
