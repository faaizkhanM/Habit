import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HabitGalleryFolder extends StatefulWidget {
  final Widget child; // The content inside (Carousel)
  final String label;

  const HabitGalleryFolder({
    super.key,
    required this.child,
    required this.label,
  });

  @override
  State<HabitGalleryFolder> createState() => _HabitGalleryFolderState();
}

class _HabitGalleryFolderState extends State<HabitGalleryFolder> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _openAnimation;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _openAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleFolder() {
    setState(() {
      _isOpen = !_isOpen;
      if (_isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: _toggleFolder,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            height: _isOpen ? 500 : 240, 
            curve: Curves.easeOutBack,
            alignment: Alignment.topCenter,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Back Panel (Tilts back slightly for depth)
                AnimatedBuilder(
                  animation: _openAnimation,
                  builder: (context, child) {
                    final angle = -_openAnimation.value * (pi / 12); // Tilt back
                    return Transform(
                      alignment: Alignment.bottomCenter,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateX(angle),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Tab (Back)
                          Positioned(
                            top: -20,
                            left: 0,
                            child: Container(
                              width: 120,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2C2C2E),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(24), 
                                  topRight: Radius.circular(24)
                                ),
                              ),
                            ),
                          ),
                          // Main Board
                          Container(
                            width: 320,
                            height: 220,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1C1C1E),
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(24),
                                bottomRight: Radius.circular(24),
                                bottomLeft: Radius.circular(24),
                              ),
                              border: Border.all(color: Colors.white12),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                // Inner Content (Slides Up + Scales)
                AnimatedBuilder(
                  animation: _openAnimation,
                  builder: (context, child) {
                    final slideY = (1.0 - _openAnimation.value) * 100;
                    final scale = 0.8 + (_openAnimation.value * 0.2); 
                    return Transform.translate(
                      offset: Offset(0, slideY), 
                      child: Transform.scale(
                        scale: scale,
                        child: Opacity(
                          opacity: _openAnimation.value.clamp(0.0, 1.0),
                          child: Container(
                            height: 400,
                            alignment: Alignment.center,
                            child: widget.child,
                          ),
                        ),
                      ),
                    );
                  },
                ),

                // Front Cover (Flips Down)
                AnimatedBuilder(
                  animation: _openAnimation,
                  builder: (context, child) {
                    final angle = _openAnimation.value * (pi / 1.7); 
                    if (angle > pi / 2) return const SizedBox.shrink();

                    return Transform(
                      alignment: Alignment.bottomCenter,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.002) 
                        ..rotateX(angle), 
                      child: _buildFrontCover(context),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFrontCover(BuildContext context) {
    return Container(
      width: 320,
      height: 220,
      decoration: BoxDecoration(
        color: const Color(0xFF3A3A3C), // Base dark grey
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
             color: Colors.black.withOpacity(0.5),
             blurRadius: 15,
             offset: const Offset(0, 10),
          )
        ],
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF48484A),
            Color(0xFF2C2C2E),
          ],
        ),
      ),
      child: Center(
        child: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Colors.black54, Colors.black87],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: const Icon(
            Icons.bolt, // Lightning bolt
            size: 100, // Large
            color: Colors.white, // Required for shader mask
          ),
        ),
      ),
    );
  }
}
