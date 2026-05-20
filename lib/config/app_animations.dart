import 'package:flutter/material.dart';

/// Reusable animation utilities for MotoGo
class AppAnimations {
  // Slide-up fade-in (for page entries)
  static Widget slideUpFadeIn({
    required Widget child,
    required AnimationController controller,
    double offsetY = 40,
    Interval interval = const Interval(0.0, 1.0, curve: Curves.easeOutCubic),
  }) {
    final slideAnimation = Tween<Offset>(
      begin: Offset(0, offsetY / 100),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: controller, curve: interval));

    final fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: controller, curve: interval));

    return SlideTransition(
      position: slideAnimation,
      child: FadeTransition(opacity: fadeAnimation, child: child),
    );
  }

  // Scale-in bounce
  static Widget scaleInBounce({
    required Widget child,
    required AnimationController controller,
    Interval interval = const Interval(0.0, 1.0, curve: Curves.elasticOut),
  }) {
    final scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: controller, curve: interval));

    return ScaleTransition(scale: scaleAnimation, child: child);
  }

  // Staggered list item animation
  static Widget staggeredListItem({
    required Widget child,
    required AnimationController controller,
    required int index,
    int totalItems = 10,
  }) {
    final start = (index / totalItems).clamp(0.0, 0.8);
    final end = ((index + 1) / totalItems).clamp(start + 0.1, 1.0);

    return slideUpFadeIn(
      child: child,
      controller: controller,
      interval: Interval(start, end, curve: Curves.easeOutCubic),
    );
  }

  // Pulse animation for live indicators
  static Widget pulse({
    required Widget child,
    Duration duration = const Duration(milliseconds: 1500),
  }) {
    return _PulseWidget(duration: duration, child: child);
  }

  // Shimmer loading effect
  static Widget shimmerBox({
    double width = double.infinity,
    double height = 20,
    double borderRadius = 8,
  }) {
    return _ShimmerBox(
      width: width,
      height: height,
      borderRadius: borderRadius,
    );
  }
}

class _PulseWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const _PulseWidget({required this.child, required this.duration});

  @override
  State<_PulseWidget> createState() => _PulseWidgetState();
}

class _PulseWidgetState extends State<_PulseWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.6, end: 1.0).animate(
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
    return FadeTransition(opacity: _animation, child: widget.child);
  }
}

class _ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const _ShimmerBox({
    required this.width,
    required this.height,
    required this.borderRadius,
  });

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.0 + 2.0 * _controller.value, 0),
              end: Alignment(-1.0 + 2.0 * _controller.value + 1.0, 0),
              colors: const [
                Color(0xFFEEEEEE),
                Color(0xFFF5F5F5),
                Color(0xFFEEEEEE),
              ],
            ),
          ),
        );
      },
    );
  }
}
