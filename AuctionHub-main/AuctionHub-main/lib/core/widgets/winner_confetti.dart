import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class WinnerConfetti extends StatefulWidget {
  final Widget child;
  final bool show;

  const WinnerConfetti({super.key, required this.child, this.show = false});

  @override
  State<WinnerConfetti> createState() => _WinnerConfettiState();
}

class _WinnerConfettiState extends State<WinnerConfetti>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didUpdateWidget(WinnerConfetti oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.show && !oldWidget.show) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.show)
          Positioned.fill(
            child: IgnorePointer(
              child: Lottie.asset(
                'assets/animations/confetti.json',
                controller: _controller,
                onLoaded: (composition) {
                  _controller.duration = composition.duration;
                  _controller.forward();
                },
                repeat: false,
              ),
            ),
          ),
      ],
    );
  }
}
