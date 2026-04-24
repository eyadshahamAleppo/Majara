import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/index.dart'; // context.colors

class FloatingStars extends StatefulWidget {
  const FloatingStars({super.key});

  @override
  State<FloatingStars> createState() => _FloatingStarsState();
}

class _FloatingStarsState extends State<FloatingStars>
    with TickerProviderStateMixin {
  late final List<_Star> _stars;
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    final random = Random();
    _stars = List.generate(
      30,
      (_) => _Star(
        size: random.nextDouble() * 3 + 2,
        x: random.nextDouble(),
        y: random.nextDouble(),
        delay: random.nextDouble() * 5,
        duration: random.nextDouble() * 3 + 2,
      ),
    );

    _controllers = _stars
        .map((s) => AnimationController(
              vsync: this,
              duration: Duration(milliseconds: (s.duration * 1000).toInt()),
            ))
        .toList();

    _animations = _controllers
        .map((c) => Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(parent: c, curve: Curves.easeInOut),
            ))
        .toList();

    for (int i = 0; i < _controllers.length; i++) {
      Future.delayed(
        Duration(milliseconds: (_stars[i].delay * 1000).toInt()),
        () {
          if (mounted) _controllers[i].repeat(reverse: true);
        },
      );
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors; // ← theme-aware colours, no isDark check needed

    return Stack(
      children: List.generate(_stars.length, (i) {
        return AnimatedBuilder(
          animation: _animations[i],
          builder: (context, _) => Positioned(
            left: _stars[i].x * MediaQuery.of(context).size.width,
            top: _stars[i].y * MediaQuery.of(context).size.height,
            child: Opacity(
              opacity: _animations[i].value * c.starOpacity,
              child: Transform.scale(
                scale: _animations[i].value,
                child: Container(
                  width: _stars[i].size,
                  height: _stars[i].size,
                  decoration: BoxDecoration(
                    color: c.starColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _Star {
  const _Star({
    required this.size,
    required this.x,
    required this.y,
    required this.delay,
    required this.duration,
  });
  final double size, x, y, delay, duration;
}
