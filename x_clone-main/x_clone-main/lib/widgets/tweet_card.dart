import 'package:flutter/material.dart';

import '../models/tweet.dart';
import '../utils/helpers.dart';

class TweetCard extends StatefulWidget {
  final Tweet fwitt;
  final bool isDetailView;
  
  const TweetCard({
    super.key,
    required this.fwitt,
    this.isDetailView = false,
  });

  @override
  State<TweetCard> createState() => _TweetCardState();
}

class _TweetCardState extends State<TweetCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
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
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      onTap: () {
        // Navigate to tweet detail
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.grey.shade200,
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Picture with subtle animation
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 300),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Opacity(
                      opacity: value,
                      child: child,
                    ),
                  );
                },
                child: CircleAvatar(
                  backgroundColor: Colors.grey.shade300,
                  radius: 24,
                  child: Text(
                    widget.fwitt.author.displayName.isNotEmpty
                        ? widget.fwitt.author.displayName[0].toUpperCase()
                        : '?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12),
              
              // Tweet Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Author Info
                    Row(
                      children: [
                        Text(
                          widget.fwitt.author.displayName,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        if (widget.fwitt.author.isVerified) ...[
                          SizedBox(width: 4),
                          Icon(
                            Icons.verified,
                            color: Colors.blue,
                            size: 18,
                          ),
                        ],
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '@${widget.fwitt.author.username} · ${Helpers.formatTimestamp(widget.fwitt.createdAt)}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 15,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    
                    // Tweet Text
                    if (widget.fwitt.content.isNotEmpty) ...[
                      SizedBox(height: 4),
                      Text(
                        widget.fwitt.content,
                        style: TextStyle(fontSize: 15),
                      ),
                    ],
                    
                    // Media Preview
                    if (widget.fwitt.mediaUrls.isNotEmpty) ...[
                      SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 200,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.grey.shade200,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              Icons.image,
                              size: 50,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ),
                      ),
                    ],
                    
                    // Interaction Buttons
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildActionButton(
                          icon: Icons.chat_bubble_outline,
                          count: widget.fwitt.replies,
                          onTap: () {},
                        ),
                        _buildActionButton(
                          icon: Icons.repeat,
                          count: widget.fwitt.retweets,
                          onTap: () {},
                        ),
                        _buildActionButton(
                          icon: widget.fwitt.isLiked
                              ? Icons.favorite
                              : Icons.favorite_border,
                          count: widget.fwitt.likes,
                          color: widget.fwitt.isLiked ? Colors.pink : null,
                          onTap: () {},
                        ),
                        _buildActionButton(
                          icon: Icons.ios_share,
                          count: 0,
                          showCount: false,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required int count,
    Color? color,
    bool showCount = true,
    required VoidCallback onTap,
  }) {
    return _AnimatedActionButton(
      onTap: onTap,
      icon: icon,
      count: count,
      color: color,
      showCount: showCount,
    );
  }
}

// Animated action button for tweet interactions
class _AnimatedActionButton extends StatefulWidget {
  final VoidCallback onTap;
  final IconData icon;
  final int count;
  final Color? color;
  final bool showCount;

  const _AnimatedActionButton({
    required this.onTap,
    required this.icon,
    required this.count,
    this.color,
    this.showCount = true,
  });

  @override
  State<_AnimatedActionButton> createState() => _AnimatedActionButtonState();
}

class _AnimatedActionButtonState extends State<_AnimatedActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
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
      onTap: () {
        _controller.forward().then((_) => _controller.reverse());
        widget.onTap();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            ScaleTransition(
              scale: _scaleAnimation,
              child: Icon(
                widget.icon,
                size: 18,
                color: widget.color ?? Colors.grey.shade600,
              ),
            ),
            if (widget.showCount && widget.count > 0) ...[
              SizedBox(width: 4),
              Text(
                Helpers.formatNumber(widget.count),
                style: TextStyle(
                  fontSize: 13,
                  color: widget.color ?? Colors.grey.shade600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
