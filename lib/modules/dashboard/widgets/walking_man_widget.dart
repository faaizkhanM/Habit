import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/providers/fitness_provider.dart';

class WalkingManWidget extends StatefulWidget {
  final Color color;
  final double size;

  const WalkingManWidget({
    super.key,
    this.color = const Color(0xFF00FF41), // Matrix/Fitness Green
    this.size = 80,
  });

  @override
  State<WalkingManWidget> createState() => _WalkingManWidgetState();
}

class _WalkingManWidgetState extends State<WalkingManWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FitnessProvider>(
      builder: (context, fitness, child) {
        // Control animation based on status
        if (fitness.isWalking && !_controller.isAnimating) {
          _controller.repeat();
        } else if (!fitness.isWalking && _controller.isAnimating) {
          _controller.stop();
        }

        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                painter: _WalkingManPainter(
                  progress: _controller.value,
                  color: widget.color,
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _WalkingManPainter extends CustomPainter {
  final double progress;
  final Color color;

  _WalkingManPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final headPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // --- Improved Kinematics for "Brisk Walk" ---
    
    // Cycle: 0..1
    // Leg swing: sin wave
    // Knee bend: max when passing (mid-cycle), min when extended
    
    // Left Leg (Back/Front)
    // Phase 0: Left leg passing (bent)
    // Phase 0.25: Left leg forward contact (straight)
    // Phase 0.5: Left leg under (straight, weight bearing)
    // Phase 0.75: Left leg back push off (straightish)
    
    // Simplified:
    // Thigh Angle: sin(progress)
    // Shin Angle: complex function of thigh (knee always bends BACK)
    
    final double phase = progress * 2 * pi;
    
    // Hip bob (vertical) - 2x frequency
    final hipBounce = sin(phase * 2) * 2;
    // Torso lean - constant forward
    final hip = Offset(cx, cy + h * 0.1 - hipBounce);
    final neck = Offset(cx + 4, cy - h * 0.28 - hipBounce); // Leaning forward

    canvas.drawLine(neck, hip, paint);
    
    // Head bob
    final headCenter = Offset(neck.dx + 2, neck.dy - (w * 0.08));
    canvas.drawCircle(headCenter, w * 0.08, headPaint);

    // Arms (Opposite to legs)
    // Shoulder position matches neck base
    final shoulder = Offset(neck.dx, neck.dy + 5); 
    
    // Right Arm (Far side - drawn first)
    _drawArm(canvas, paint, shoulder, h * 0.28, phase + pi); // Opposite phase

    // Left Leg (Far side - drawn first)
    // Phase offset for left leg is PI (180 deg) from right
    _drawAdvancedLeg(canvas, paint, hip, h * 0.38, phase + pi);

    // Right Leg (Near side - drawn last)
    paint.color = color; // Ensure color
    _drawAdvancedLeg(canvas, paint, hip, h * 0.38, phase);

    // Left Arm (Near side - drawn last)
    _drawArm(canvas, paint, shoulder, h * 0.28, phase);
  }

  void _drawAdvancedLeg(Canvas canvas, Paint paint, Offset hip, double fullLen, double phase) {
      // Thigh Swing: +/- 30 degrees (0.5 radians)
      final thighAngle = sin(phase) * 0.6; 
      
      // Knee Bend:
      // Knee bends when leg swings forward (recovery) -> sin(phase) > 0 ??
      // Actually knee bends most when passing through (phase ~ 0 or pi)
      // And straightens at extremes (+/- 1)
      // Let's approximate: 
      // Shin angle is relative to thigh. 
      // When thigh is forward (positive), knee is straight (shin ~ thigh).
      // When thigh is back (negative), knee is straight (push off).
      // When thigh is returning (transition), knee bends.
      
      double kneeFlex = 0;
      // If swinging forward (cos(phase) > 0 is velocity forward), bend knee to clear ground
      // Complex walk cycle math simplified:
      
      // Base walk cycle logic:
      // 1. Thigh drives
      // 2. Knee lags slightly
      
      double shinAngle = thighAngle; // Default straight
      
      // Add knee bend logic
      // Bend knee if 'lifting' ? 
      // Simple hack: 
      // If we are in the "back to front" swing, bend knee.
      // That corresponds to cos(phase) > 0 (forward velocity).
      
      if (cos(phase) > 0) {
         // Lifting phase
         kneeFlex = 0.8 * sin(phase); // Bend back
         if (kneeFlex < 0) kneeFlex = 0;
      }
      
      // Calculate joints
      final thighLen = fullLen * 0.5;
      final shinLen = fullLen * 0.5;
      
      final kneeX = hip.dx + sin(thighAngle) * thighLen;
      final kneeY = hip.dy + cos(thighAngle) * thighLen;
      
      final totalShinAngle = thighAngle - kneeFlex; // Bend backwards
      
      final footX = kneeX + sin(totalShinAngle) * shinLen;
      final footY = kneeY + cos(totalShinAngle) * shinLen;
      
      // Draw
      canvas.drawLine(hip, Offset(kneeX, kneeY), paint);
      canvas.drawLine(Offset(kneeX, kneeY), Offset(footX, footY), paint);
  }

  void _drawArm(Canvas canvas, Paint paint, Offset shoulder, double len, double phase) {
      final angle = sin(phase) * 0.7; // Arm swing amplitude
      
      // Elbow slightly bent always
      final elbowAngle = 0.3; // Fixed bend
      
      final upperLen = len * 0.5;
      final lowerLen = len * 0.5;
      
      final elbowX = shoulder.dx + sin(angle) * upperLen;
      final elbowY = shoulder.dy + cos(angle) * upperLen;
      
      final handX = elbowX + sin(angle + elbowAngle) * lowerLen;
      final handY = elbowY + cos(angle + elbowAngle) * lowerLen;
      
      canvas.drawLine(shoulder, Offset(elbowX, elbowY), paint);
      canvas.drawLine(Offset(elbowX, elbowY), Offset(handX, handY), paint);
  }

  @override
  bool shouldRepaint(covariant _WalkingManPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
