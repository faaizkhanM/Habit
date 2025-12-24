import 'dart:math';
import 'package:flutter/material.dart';

class CircularRevealRoute extends PageRouteBuilder {
  final Widget page;
  final Offset? centerOffset;

  CircularRevealRoute({required this.page, this.centerOffset})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 800),
          reverseTransitionDuration: const Duration(milliseconds: 500),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return ClipPath(
              clipper: CircularRevealClipper(
                revealPercent: animation.value,
                centerOffset: centerOffset,
              ),
              child: child,
            );
          },
        );
}

class CircularRevealClipper extends CustomClipper<Path> {
  final double revealPercent;
  final Offset? centerOffset;

  CircularRevealClipper({required this.revealPercent, this.centerOffset});

  @override
  Path getClip(Size size) {
    final center = centerOffset ?? Offset(size.width / 2, size.height / 2);

    // Calculate maximum radius to cover the screen from the center

 
    // Simplified max radius: distance to furthest corner
    final double maxRadius = sqrt(pow(size.width, 2) + pow(size.height, 2));

    final radius = maxRadius * revealPercent;

    final path = Path();
    path.addOval(Rect.fromCircle(center: center, radius: radius));
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => true;
}
