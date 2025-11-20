import 'package:flutter/material.dart';

class MatchedCardAnimator extends StatefulWidget {
  final Widget child;
  final bool isMatched;

  const MatchedCardAnimator({
    super.key,
    required this.child,
    required this.isMatched,
  });

  @override
  State<MatchedCardAnimator> createState() => _MatchedCardAnimatorState();
}

class _MatchedCardAnimatorState extends State<MatchedCardAnimator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    if (widget.isMatched) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant MatchedCardAnimator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isMatched && !oldWidget.isMatched) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value,
          child: Transform.scale(scale: _animation.value, child: widget.child),
        );
      },
    );
  }
}
