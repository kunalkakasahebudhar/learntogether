import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Fade in animation widget
class FadeInAnimation extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  const FadeInAnimation({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
  });

  @override
  Widget build(BuildContext context) {
    return child.animate().fadeIn(
      delay: delay,
      duration: duration,
      curve: Curves.easeOut,
    );
  }
}

/// Slide in from bottom animation
class SlideInAnimation extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset begin;

  const SlideInAnimation({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
    this.begin = const Offset(0, 0.3),
  });

  @override
  Widget build(BuildContext context) {
    return child
        .animate()
        .fadeIn(delay: delay, duration: duration, curve: Curves.easeOut)
        .slideY(
          begin: begin.dy,
          end: 0,
          delay: delay,
          duration: duration,
          curve: Curves.easeOut,
        );
  }
}

/// Scale in animation
class ScaleInAnimation extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  const ScaleInAnimation({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
  });

  @override
  Widget build(BuildContext context) {
    return child
        .animate()
        .scale(
          begin: const Offset(0.8, 0.8),
          end: const Offset(1, 1),
          delay: delay,
          duration: duration,
          curve: Curves.easeOut,
        )
        .fadeIn(delay: delay, duration: duration, curve: Curves.easeOut);
  }
}

/// Shimmer loading animation
class ShimmerAnimation extends StatelessWidget {
  final Widget child;
  final Duration duration;

  const ShimmerAnimation({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  Widget build(BuildContext context) {
    return child
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: duration, color: Colors.white.withOpacity(0.3));
  }
}

/// Bounce animation for buttons
class BounceAnimation extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const BounceAnimation({super.key, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: child
          .animate(onPlay: (controller) => controller.forward())
          .scale(
            begin: const Offset(1, 1),
            end: const Offset(0.95, 0.95),
            duration: const Duration(milliseconds: 100),
          )
          .then()
          .scale(
            begin: const Offset(0.95, 0.95),
            end: const Offset(1, 1),
            duration: const Duration(milliseconds: 100),
          ),
    );
  }
}

/// Animated card with hover effect
class AnimatedCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets? padding;
  final BorderRadius? borderRadius;
  final Color? color;
  final List<BoxShadow>? boxShadow;

  const AnimatedCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.borderRadius,
    this.color,
    this.boxShadow,
  });

  @override
  State<AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<AnimatedCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.identity()..scale(_isPressed ? 0.97 : 1.0),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.color ?? Colors.white,
          borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
          boxShadow:
              widget.boxShadow ??
              [
                BoxShadow(
                  color: Colors.black.withOpacity(_isPressed ? 0.02 : 0.05),
                  blurRadius: _isPressed ? 5 : 10,
                  offset: Offset(0, _isPressed ? 2 : 4),
                ),
              ],
        ),
        child: widget.child,
      ),
    );
  }
}

/// Pulse animation for notifications
class PulseAnimation extends StatelessWidget {
  final Widget child;
  final Duration duration;

  const PulseAnimation({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1000),
  });

  @override
  Widget build(BuildContext context) {
    return child
        .animate(onPlay: (controller) => controller.repeat())
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.1, 1.1),
          duration: duration,
          curve: Curves.easeInOut,
        );
  }
}

/// Staggered list animation
class StaggeredListAnimation extends StatelessWidget {
  final Widget child;
  final int index;
  final Duration delay;

  const StaggeredListAnimation({
    super.key,
    required this.child,
    required this.index,
    this.delay = const Duration(milliseconds: 100),
  });

  @override
  Widget build(BuildContext context) {
    return child
        .animate()
        .fadeIn(
          delay: delay * index,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        )
        .slideY(
          begin: 0.2,
          end: 0,
          delay: delay * index,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
  }
}
