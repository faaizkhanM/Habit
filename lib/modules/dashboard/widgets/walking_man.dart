import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WalkingMan extends StatefulWidget {
  const WalkingMan({super.key});

  @override
  State<WalkingMan> createState() => _WalkingManState();
}

class _WalkingManState extends State<WalkingMan> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(begin: -1.0, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  // Calculate position: -1.0 is left off-screen, 1.0 is right off-screen
                  // We map -1..1 to -50..(width + 50) roughly
                  final double position = (_animation.value + 1) / 2 * (width + 60) - 30;
                  
                  return Stack(
                    children: [
                      Container(height: 50), // Placeholder for height
                      Positioned(
                        left: position,
                        child: const Icon(
                          Icons.directions_walk,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              "Closing your rings everyday is a great way to stay active.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.white70,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
