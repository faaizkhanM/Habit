import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VinylCard {
  final String title;
  final String description;
  final Color color;
  final IconData icon;

  VinylCard({
    required this.title,
    required this.description,
    required this.color,
    required this.icon,
  });
}

class HabitFitnessVinylStack extends StatefulWidget {
  final VoidCallback onClose;
  const HabitFitnessVinylStack({super.key, required this.onClose});

  @override
  State<HabitFitnessVinylStack> createState() => _HabitFitnessVinylStackState();
}

class _HabitFitnessVinylStackState extends State<HabitFitnessVinylStack> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  List<VinylCard> _cards = [];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    // Mock Data for the "Vinyls"
    _cards = [
      VinylCard(
        title: "Daily Focus",
        description: "Consistency is key. Even 1% progress is progress.",
        color: const Color(0xFFE57373), // Red accent
        icon: Icons.track_changes,
      ),
      VinylCard(
        title: "Fitness Tip",
        description: "Drink water before every meal to stay hydrated and manage appetite.",
        color: const Color(0xFF64B5F6), // Blue accent
        icon: Icons.fitness_center,
      ),
      VinylCard(
        title: "Habit Hack",
        description: "Stack your habits. Do a new habit immediately after an existing one.",
        color: const Color(0xFF81C784), // Green accent
        icon: Icons.build,
      ),
       VinylCard(
        title: "Motivation",
        description: "Your only limit is your mind. Push through the resistance.",
        color: const Color(0xFFFFB74D), // Orange accent
        icon: Icons.lightbulb,
      ),
    ];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _shuffle() {
    if (_controller.isAnimating) return;
    _controller.forward(from: 0.0).then((_) {
      setState(() {
        _currentIndex = (_currentIndex + 1) % _cards.length;
      });
      _controller.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.9), // Dimmed background
      body: GestureDetector(
        onTap: _shuffle, // Tap anywhere to shuffle
        child: Stack(
          alignment: Alignment.center,
          children: [
             // Close button
             Positioned(
               top: 40,
               right: 20,
               child: IconButton(
                 icon: const Icon(Icons.close, color: Colors.white, size: 30),
                 onPressed: widget.onClose,
               ),
             ),
             Positioned(
               top: 60,
               left: 20,
               child: Text(
                 "DAILY INTEL",
                 style: GoogleFonts.spaceMono(
                   color: Colors.white24,
                   fontSize: 40,
                   fontWeight: FontWeight.bold,
                 ),
               ),
             ),
            
            // The Stack of Vinyls
            // We render 3 cards: Previous (exiting), Current, Next
            // Actually, simplified: Just render Current and Next, animate Current away.
            for (int i = _cards.length - 1; i >= 0; i--)
               _buildCardItem(i),
               
            Positioned(
              bottom: 50,
              child: Text(
                "TAP TO SHUFFLE",
                style: GoogleFonts.inter(color: Colors.white38, letterSpacing: 2),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildCardItem(int index) {
    // Calculate relative index based on current
    int relativeIndex = (index - _currentIndex + _cards.length) % _cards.length;
    
    // Show only first 3 for performance/visuals
    if (relativeIndex > 2) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Animation Logic
        // Top card (relativeIndex 0): Flips out/slides away based on controller
        // Next cards: Move up the stack
        
        double yOffset = relativeIndex * 15.0; // Stack offset
        double scale = 1.0 - (relativeIndex * 0.05);
        double angle = 0.0;
        double opacity = 1.0;
        
        // If this is the active card (0) being reshuffled
        if (relativeIndex == 0) {
           // Animation phase: 0 -> 1
           // Slide out to right and rotate
           double anim = _controller.value;
           
           // Flip effect
           angle = anim * (pi / 4); // Twist
           
           // Slide away
           double slide = anim * 400;
           
           // Return transform
           return Transform(
             alignment: Alignment.center,
             transform: Matrix4.identity()
               ..setEntry(3, 2, 0.001) // Perspective
               ..translate(slide, 0, 0) // Slide right
               ..rotateZ(angle) // Rotate
               ..rotateY(-anim * pi / 2), // Flip away
             child: _buildVinylCard(_cards[index]),
           );
        }

        // Background cards moving up
        if (_controller.value > 0) {
           // Interpolate towards the position of (relativeIndex - 1)
           double anim = _controller.value;
           double targetY = (relativeIndex - 1) * 15.0;
           double targetScale = 1.0 - ((relativeIndex - 1) * 0.05);
           
           // Clamp for the new "Top" card coming from index 1 -> 0
           if (relativeIndex == 1) {
             // 1 -> 0
             yOffset = yOffset + (0 - yOffset) * anim;
             scale = scale + (1.0 - scale) * anim;
           } else if (relativeIndex == 2) {
             // 2 -> 1
             yOffset = yOffset + (15.0 - yOffset) * anim;
             scale = scale + (0.95 - scale) * anim;
           }
        }
        
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..translate(-relativeIndex * 10.0, -yOffset, 0) // Stagger left and up
            ..rotateZ(-relativeIndex * 0.05) // Slight fan rotation
            ..scale(scale),
          child: _buildVinylCard(_cards[index]),
        );
      },
    );
  }

  Widget _buildVinylCard(VinylCard card) {
    return Container(
      width: 280,
      height: 380,
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(10, 10),
          )
        ],
      ),
      child: Stack(
        children: [
          // "Vinyl" Record peeking out side (optional, user said "sort of thing")
          // Let's make it look like an Album Cover
          Positioned.fill(
             child: ClipRRect(
               borderRadius: BorderRadius.circular(20),
               child: Container(
                 decoration: BoxDecoration(
                   gradient: LinearGradient(
                     colors: [card.color.withOpacity(0.2), card.color.withOpacity(0.05)],
                     begin: Alignment.topLeft,
                     end: Alignment.bottomRight,
                   )
                 ),
                 child: Stack(
                   children: [
                      // Big Icon
                      Positioned(
                        right: -40,
                        bottom: -40,
                        child: Icon(card.icon, size: 200, color: card.color.withOpacity(0.1)),
                      ),
                      
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: card.color.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    card.title.toUpperCase(),
                                    style: GoogleFonts.spaceMono(
                                      color: card.color,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  card.description,
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 24,
                                    height: 1.4,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "DAILY INTEL", 
                                  style: GoogleFonts.spaceMono(color: Colors.white24, fontSize: 10)
                                ),
                                Icon(Icons.graphic_eq, color: card.color, size: 20),
                              ],
                            )
                          ],
                        ),
                      )
                   ],
                 ),
               ),
             ),
          ),
        ],
      ),
    );
  }
}
