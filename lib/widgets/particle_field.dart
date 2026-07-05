import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Slow drifting particle field with three depth layers.
/// Deeper particles are smaller, dimmer, and move slower — the
/// parallax is what sells the depth behind the tilting cards.
class ParticleField extends StatefulWidget {
  final int count;
  const ParticleField({super.key, this.count = 90});

  @override
  State<ParticleField> createState() => _ParticleFieldState();
}

class _Particle {
  final double x, y; // 0..1 seed position
  final double depth; // 0 (far) .. 1 (near)
  final double phase;
  const _Particle(this.x, this.y, this.depth, this.phase);
}

class _ParticleFieldState extends State<ParticleField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  )..repeat();

  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final rnd = math.Random(7);
    _particles = List.generate(
      widget.count,
      (_) => _Particle(rnd.nextDouble(), rnd.nextDouble(), rnd.nextDouble(),
          rnd.nextDouble() * math.pi * 2),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return CustomPaint(painter: _Painter(_particles, 0));
    }
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) =>
          CustomPaint(painter: _Painter(_particles, _c.value)),
    );
  }
}

class _Painter extends CustomPainter {
  final List<_Particle> particles;
  final double t; // 0..1

  _Painter(this.particles, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final speed = 0.02 + p.depth * 0.06;
      final dx = (p.x + t * speed) % 1.0;
      final dy =
          (p.y + math.sin(t * math.pi * 2 + p.phase) * 0.008 * (1 + p.depth))
              .clamp(0.0, 1.0);

      final radius = 0.6 + p.depth * 1.8;
      final opacity = 0.10 + p.depth * 0.35;
      paint.color = Color.lerp(
        Palette.violet,
        Palette.cyan,
        p.depth,
      )!
          .withOpacity(opacity);
      canvas.drawCircle(Offset(dx * size.width, dy * size.height), radius, paint);
    }
  }

  @override
  bool shouldRepaint(_Painter old) => old.t != t;
}
