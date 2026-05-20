import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class SuccessCelebration extends StatefulWidget {
  final Widget child;

  const SuccessCelebration({super.key, required this.child});

  static _SuccessCelebrationState? of(BuildContext context) {
    return context.findAncestorStateOfType<_SuccessCelebrationState>();
  }

  @override
  State<SuccessCelebration> createState() => _SuccessCelebrationState();
}

class _SuccessCelebrationState extends State<SuccessCelebration>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  final List<_Particle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  void _onTick(Duration elapsed) {
    if (_particles.isEmpty) {
      _ticker.stop();
      return;
    }

    setState(() {
      for (int i = _particles.length - 1; i >= 0; i--) {
        final p = _particles[i];
        p.update();
        if (p.opacity <= 0.05) {
          _particles.removeAt(i);
        }
      }
    });
  }

  // --- TRIGGER CELEBRATION FROM ANY CHILD ---
  void trigger({Offset? position}) {
    final Size size = MediaQuery.of(context).size;
    final Offset spawnPoint = position ?? Offset(size.width / 2, size.height * 0.4);

    _particles.clear();

    final List<Color> colors = [
      const Color(0xFF8A2387), // Velvet
      const Color(0xFFE94057), // Coral
      const Color(0xFFF27121), // Sunset
      const Color(0xFF00c6ff), // Cyan
      const Color(0xFF0072ff), // Blue
      const Color(0xFF00FF87), // Emerald Green
      Colors.yellowAccent,
    ];

    // Spawn 50 particles
    for (int i = 0; i < 50; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final speed = 3.0 + _random.nextDouble() * 8.0;
      final sizeVal = 6.0 + _random.nextDouble() * 8.0;
      final color = colors[_random.nextInt(colors.length)];
      final shape = _random.nextBool() ? _ParticleShape.circle : _ParticleShape.star;

      _particles.add(
        _Particle(
          x: spawnPoint.dx,
          y: spawnPoint.dy,
          vx: cos(angle) * speed,
          vy: sin(angle) * speed - 2.0, // Slight upward bias
          size: sizeVal,
          color: color,
          shape: shape,
          opacity: 1.0,
          gravity: 0.15,
          drag: 0.96,
        ),
      );
    }

    if (!_ticker.isTicking) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_particles.isNotEmpty)
          IgnorePointer(
            child: CustomPaint(
              size: Size.infinite,
              painter: _CelebrationPainter(particles: _particles),
            ),
          ),
      ],
    );
  }
}

enum _ParticleShape { circle, star }

class _Particle {
  double x;
  double y;
  double vx;
  double vy;
  double size;
  Color color;
  _ParticleShape shape;
  double opacity;
  double gravity;
  double drag;

  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.shape,
    required this.opacity,
    required this.gravity,
    required this.drag,
  });

  void update() {
    x += vx;
    y += vy;
    vx *= drag;
    vy *= drag;
    vy += gravity; // Gravity pull downwards
    opacity -= 0.015; // Slow fade
    if (opacity < 0) opacity = 0;
  }
}

class _CelebrationPainter extends CustomPainter {
  final List<_Particle> particles;

  _CelebrationPainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..style = PaintingStyle.fill;

    for (var p in particles) {
      paint.color = p.color.withOpacity(p.opacity);

      if (p.shape == _ParticleShape.circle) {
        canvas.drawCircle(Offset(p.x, p.y), p.size / 2, paint);
      } else {
        // Draw a simple 4-point star for high efficiency and speed
        final Path starPath = Path();
        starPath.moveTo(p.x, p.y - p.size); // top
        starPath.lineTo(p.x + p.size / 4, p.y - p.size / 4);
        starPath.lineTo(p.x + p.size, p.y); // right
        starPath.lineTo(p.x + p.size / 4, p.y + p.size / 4);
        starPath.lineTo(p.x, p.y + p.size); // bottom
        starPath.lineTo(p.x - p.size / 4, p.y + p.size / 4);
        starPath.lineTo(p.x - p.size, p.y); // left
        starPath.lineTo(p.x - p.size / 4, p.y - p.size / 4);
        starPath.close();

        canvas.drawPath(starPath, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationPainter oldDelegate) {
    return true; // Particles animate every frame
  }
}
