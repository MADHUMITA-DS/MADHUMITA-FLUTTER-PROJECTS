import 'dart:async';
import 'package:flutter/material.dart';

class CountdownTimer extends StatefulWidget {
  final DateTime endTime;
  final VoidCallback? onTimerEnd;
  final bool showDays;
  final TextStyle? textStyle;
  final Color? progressColor;

  const CountdownTimer({
    super.key,
    required this.endTime,
    this.onTimerEnd,
    this.showDays = true,
    this.textStyle,
    this.progressColor,
  });

  @override
  State<CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer>
    with SingleTickerProviderStateMixin {
  late Timer _timer;
  Duration _remaining = Duration.zero;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    
    _calculateRemaining();
    _startTimer();
  }

  void _calculateRemaining() {
    final now = DateTime.now();
    setState(() {
      _remaining = widget.endTime.difference(now);
      if (_remaining.isNegative) {
        _remaining = Duration.zero;
      }
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _calculateRemaining();
      
      if (_remaining == Duration.zero) {
        timer.cancel();
        widget.onTimerEnd?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = _remaining.inDays;
    final hours = _remaining.inHours % 24;
    final minutes = _remaining.inMinutes % 60;
    final seconds = _remaining.inSeconds % 60;

    final isUrgent = _remaining.inHours < 1;
    final progressColor = widget.progressColor ??
        (isUrgent ? Colors.red : theme.colorScheme.primary);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isUrgent
            ? Colors.red.withOpacity(0.1)
            : theme.colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: progressColor.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isUrgent)
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: 0.5 + (_animationController.value * 0.5),
                      child: Icon(
                        Icons.timer,
                        color: progressColor,
                        size: 20,
                      ),
                    );
                  },
                )
              else
                Icon(Icons.timer_outlined, color: progressColor, size: 20),
              const SizedBox(width: 8),
              
              Text(
                isUrgent ? 'ENDING SOON!' : 'Time Remaining',
                style: (widget.textStyle ?? theme.textTheme.titleSmall)
                    ?.copyWith(
                  color: progressColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.showDays && days > 0) ...[
                _TimeUnit(
                  value: days,
                  label: 'Days',
                  color: progressColor,
                ),
                _TimeSeparator(color: progressColor),
              ],
              
              _TimeUnit(
                value: hours,
                label: 'Hours',
                color: progressColor,
              ),
              _TimeSeparator(color: progressColor),
              
              _TimeUnit(
                value: minutes,
                label: 'Mins',
                color: progressColor,
              ),
              _TimeSeparator(color: progressColor),
              
              _TimeUnit(
                value: seconds,
                label: 'Secs',
                color: progressColor,
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _calculateProgress(),
              backgroundColor: progressColor.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation(progressColor),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  double _calculateProgress() {
    // Assuming auction typically lasts 7 days
    const totalDuration = Duration(days: 7);
    final elapsed = totalDuration - _remaining;
    return (elapsed.inSeconds / totalDuration.inSeconds).clamp(0.0, 1.0);
  }
}

class _TimeUnit extends StatelessWidget {
  final int value;
  final String label;
  final Color color;

  const _TimeUnit({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value.toString().padLeft(2, '0'),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _TimeSeparator extends StatelessWidget {
  final Color color;

  const _TimeSeparator({required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        ':',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
