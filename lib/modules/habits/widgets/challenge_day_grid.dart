import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ChallengeDayGrid extends StatelessWidget {
  final int totalDays;
  final int currentStreak;
  final Function(int dayIndex) onDayTap;
  final Map<int, String?> completedDays;
  final ImageProvider Function(String path) imageProviderBuilder;

  const ChallengeDayGrid({
    super.key,
    this.totalDays = 66,
    required this.currentStreak,
    required this.onDayTap,
    required this.completedDays,
    required this.imageProviderBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6, 
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.85, 
      ),
      itemCount: totalDays,
      itemBuilder: (context, index) {
        final dayNum = index + 1;
        final isCompleted = completedDays.containsKey(dayNum);
        // Logic: You can only complete the next available day
        final nextDayToComplete = completedDays.length + 1;
        final isCurrent = dayNum == nextDayToComplete;
        final isLocked = dayNum > nextDayToComplete;

        return GestureDetector(
          onTap: () {
            if (!isLocked) {
              onDayTap(dayNum);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Don't get ahead of yourself! One day at a time.")),
              );
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              color: isCompleted ? Colors.transparent : (isCurrent ? const Color(0xFF2C2C2E) : Colors.black12),
              border: Border.all(
                color: isCompleted 
                    ? const Color(0xFF4ECDC4) 
                    : (isCurrent ? Colors.white : Colors.white12),
                width: isCurrent ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(8),
              image: isCompleted && completedDays[dayNum] != null
                  ? DecorationImage(
                      image: imageProviderBuilder(completedDays[dayNum]!),
                      fit: BoxFit.cover,
                      opacity: 0.8,
                    )
                  : null,
            ),
            child: Stack(
              children: [
                Center(
                  child: isCompleted
                      ? const Icon(Icons.check_circle, color: Color(0xFF4ECDC4), size: 20)
                      : Text(
                          "$dayNum",
                          style: GoogleFonts.spaceMono(
                            color: isCurrent ? Colors.white : Colors.white24,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
                if (isCurrent)
                   Positioned(
                     bottom: 4,
                     right: 0,
                     left: 0,
                     child: Center(
                       child: Container(
                         width: 6,
                         height: 6,
                         decoration: const BoxDecoration(
                           color: Colors.redAccent,
                           shape: BoxShape.circle,
                         ),
                       ),
                     ),
                   )
              ],
            ),
          ),
        );
      },
    );
  }
}
