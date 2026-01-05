import 'dart:math';
import 'package:flutter/material.dart';

class HourglassLoader extends StatefulWidget {
  final double size;
  final Color color;
  final Duration duration;
  final VoidCallback? onCompleted;

  const HourglassLoader({
    super.key,
    this.size = 50.0,
    this.color = const Color(0xFF4ECDC4),
    this.duration = const Duration(seconds: 2),
    this.onCompleted,
  });

  @override
  State<HourglassLoader> createState() => _HourglassLoaderState();
}

class _HourglassLoaderState extends State<HourglassLoader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _controller.forward().then((_) {
      if (widget.onCompleted != null) widget.onCompleted!();
    });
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
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _HourglassPainter(
            progress: _controller.value,
            color: widget.color,
          ),
        );
      },
    );
  }
}

class _HourglassPainter extends CustomPainter {
  final double progress;
  final Color color;

  _HourglassPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill; // Fill for sand

    final outlinePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final w = size.width;
    final h = size.height;
    final centerX = w / 2;
    final centerY = h / 2;

    // Hourglass Outline Path
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(w, 0);
    path.lineTo(centerX + 4, centerY); // Neck
    path.lineTo(w, h);
    path.lineTo(0, h);
    path.lineTo(centerX - 4, centerY); // Neck
    path.close();

    canvas.drawPath(path, outlinePaint);

    // Sand Animation
    // Top Sand (Emptying)
    final topSandHeight = (h / 2) * (1 - progress);
    if (topSandHeight > 0) {
      final topSandPath = Path();
      topSandPath.moveTo(0, 0);
      topSandPath.lineTo(w, 0);
      // Simplify logic: Top triangle shrinking
      // Calculate width at current height
      // Interpolate
      topSandPath.lineTo(centerX + (w/2 * (1-progress)), (h/2) * progress); 
      topSandPath.lineTo(centerX - (w/2 * (1-progress)), (h/2) * progress);
      // This geometry is a bit complex for a simple fill, let's approximate with a rect clip or simple rect fill if easier,
      // but sticking to triangle logic is better.
      // Actually simpler:
      // Draw full top triangle, clip rect from top? No.
      // Draw shrinking triangle.
      
      // Let's use a simpler "Bar" logic for the request "animated load bar" combined with hourglass look.
      // But user said "hourglass or animated load bar".
      // Let's stick to filling the bottom, emptying the top.
      
      canvas.drawRect(Rect.fromLTRB(2, (h/2) * progress, w-2, h/2 - 2), paint);
    }

    // Drop Stream
    if (progress < 1.0) {
      canvas.drawLine(Offset(centerX, centerY), Offset(centerX, h), paint..strokeWidth=2);
    }

    // Bottom Sand (Filling)
    final bottomSandLevel = (h / 2) * progress;
    if (bottomSandLevel > 0) {
      // Fill from bottom up
      canvas.drawRect(Rect.fromLTRB(2, h - bottomSandLevel, w-2, h), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HourglassPainter oldDelegate) => oldDelegate.progress != progress;
}
