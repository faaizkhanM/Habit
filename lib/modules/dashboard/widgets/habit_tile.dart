import 'package:flutter/material.dart';
import '../../../data/models/habit.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/roast_helper.dart';
import 'package:google_fonts/google_fonts.dart';

class HabitTile extends StatelessWidget {
  final Habit habit;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const HabitTile({
    super.key,
    required this.habit,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = habit.isCompleted;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isCompleted 
              ? AppColors.success 
              : Theme.of(context).cardColor.withValues(alpha: 0.6), // More transparent
          borderRadius: BorderRadius.circular(32), // More rounded
          border: Border.all(
            color: isCompleted 
                ? Colors.transparent 
                : Colors.white.withValues(alpha: 0.05), // Subtle border
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1), // Softer shadow
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20), // More padding
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 24.0), // Space for menu
                  child: Text(
                    habit.title,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isCompleted ? Colors.black : Theme.of(context).textTheme.bodyLarge?.color,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  RoastHelper.getHabitRoast(isCompleted),
                  style: GoogleFonts.spaceMono(
                    fontSize: 12,
                    color: isCompleted ? Colors.black.withValues(alpha: 0.7) : Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Positioned(
              top: -12,
              right: -12,
              child: PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_vert, 
                  color: isCompleted ? Colors.black54 : Colors.white24,
                  size: 20,
                ),
                color: const Color(0xFF1C1C1E),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                onSelected: (value) {
                  if (value == 'gallery' && onLongPress != null) {
                    onLongPress!();
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'gallery',
                    child: Row(
                      children: [
                        const Icon(Icons.photo_library, size: 18, color: Colors.white),
                        const SizedBox(width: 12),
                        Text(
                          "Open Gallery",
                          style: GoogleFonts.inter(color: Colors.white, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
