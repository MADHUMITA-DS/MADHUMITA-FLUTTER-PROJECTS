import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/tweet_provider.dart';

class ComposeTweetScreen extends StatefulWidget {
  const ComposeTweetScreen({super.key});

  @override
  State<ComposeTweetScreen> createState() => _ComposeTweetScreenState();
}

class _ComposeTweetScreenState extends State<ComposeTweetScreen>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  
  bool _isLoading = false;
  List<XFile> _selectedMedia = [];

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.05),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );

    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 16,
            ),
          ),
        ),
        leadingWidth: 80,
        actions: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _AnimatedPostButton(
              onPressed: _canPost() && !_isLoading ? _postTweet : null,
              isLoading: _isLoading,
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _controller,
                        maxLines: null,
                        maxLength: 280,
                        autofocus: true,
                        style: TextStyle(fontSize: 18, color: Colors.black87),
                        decoration: InputDecoration(
                          hintText: "What's happening?",
                          hintStyle: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 18,
                          ),
                          border: InputBorder.none,
                          counterStyle: TextStyle(color: Colors.grey.shade600),
                        ),
                        onChanged: (text) {
                          setState(() {});
                        },
                      ),
                      
                      if (_selectedMedia.isNotEmpty) ...[
                        SizedBox(height: 16),
                        _buildMediaPreview(),
                      ],
                    ],
                  ),
                ),
              ),
              
              Divider(height: 1, thickness: 0.5),
              
              _buildBottomToolbar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaPreview() {
    return SizedBox(
      height: _selectedMedia.length == 1 ? 300 : 200,
      child: _selectedMedia.length == 1
          ? _buildSingleMediaPreview(_selectedMedia[0], 0)
          : GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _selectedMedia.length,
              itemBuilder: (context, index) {
                return _buildSingleMediaPreview(_selectedMedia[index], index);
              },
            ),
    );
  }

  Widget _buildSingleMediaPreview(XFile media, int index) {
    final isVideo = media.path.endsWith('.mp4') || 
                    media.path.endsWith('.mov') || 
                    media.path.endsWith('.avi');

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(
            scale: 0.8 + (0.2 * value),
            child: child,
          ),
        );
      },
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey.shade200,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: isVideo
                  ? Container(
                      color: Colors.black,
                      child: Center(
                        child: Icon(
                          Icons.play_circle_outline,
                          size: 60,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : Image.file(
                      File(media.path),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
            ),
          ),
          
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedMedia.removeAt(index);
                });
              },
              child: Container(
                padding: EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomToolbar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.image_outlined, color: Colors.black87),
            onPressed: _selectedMedia.length < 4 ? _pickImages : null,
            tooltip: 'Add photos',
          ),
          IconButton(
            icon: Icon(Icons.gif_box_outlined, color: Colors.black87),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('GIF picker coming soon')),
              );
            },
            tooltip: 'Add GIF',
          ),
          IconButton(
            icon: Icon(Icons.videocam_outlined, color: Colors.black87),
            onPressed: _selectedMedia.isEmpty ? _pickVideo : null,
            tooltip: 'Add video',
          ),
          IconButton(
            icon: Icon(Icons.poll_outlined, color: Colors.black87),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Poll feature coming soon')),
              );
            },
            tooltip: 'Create poll',
          ),
          Spacer(),
          
          if (_controller.text.isNotEmpty)
            SizedBox(
              width: 32,
              height: 32,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: _controller.text.length / 280,
                    strokeWidth: 3,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _controller.text.length > 260
                          ? Colors.red
                          : Colors.black87,
                    ),
                  ),
                  if (_controller.text.length > 260)
                    Text(
                      '${280 - _controller.text.length}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (images.isNotEmpty) {
        setState(() {
          int remaining = 4 - _selectedMedia.length;
          _selectedMedia.addAll(images.take(remaining));
        });
      }
    } catch (e) {
      _showError('Failed to pick images: $e');
    }
  }

  Future<void> _pickVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: Duration(minutes: 2, seconds: 20),
      );

      if (video != null) {
        setState(() {
          _selectedMedia = [video];
        });
      }
    } catch (e) {
      _showError('Failed to pick video: $e');
    }
  }

  bool _canPost() {
    return (_controller.text.trim().isNotEmpty || _selectedMedia.isNotEmpty) &&
        _controller.text.length <= 280;
  }

  Future<void> _postTweet() async {
    if (!_canPost()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final tweetProvider = Provider.of<TweetProvider>(context, listen: false);
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      List<String> mediaPaths = _selectedMedia.map((xFile) => xFile.path).toList();
      
      await tweetProvider.addFwitt(
        _controller.text.trim(),
        mediaPaths: mediaPaths,
      );

      if (!mounted) return;
      
      navigator.pop();
    
      messenger.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Your post was sent'),
              ],
            ),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            duration: Duration(seconds: 2),
          ),
      );
    } catch (e) {
      _showError('Failed to post: $e');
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _controller.dispose();
    super.dispose();
  }
}

// Animated post button
class _AnimatedPostButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool isLoading;

  const _AnimatedPostButton({
    required this.onPressed,
    required this.isLoading,
  });

  @override
  State<_AnimatedPostButton> createState() => _AnimatedPostButtonState();
}

class _AnimatedPostButtonState extends State<_AnimatedPostButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onPressed != null ? (_) => _controller.forward() : null,
      onTapUp: widget.onPressed != null
          ? (_) {
              _controller.reverse();
              widget.onPressed!();
            }
          : null,
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: widget.onPressed == null
                ? Colors.grey.shade300
                : Colors.black,
            borderRadius: BorderRadius.circular(20),
            boxShadow: widget.onPressed != null
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'Post',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: widget.onPressed == null
                          ? Colors.grey.shade500
                          : Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
