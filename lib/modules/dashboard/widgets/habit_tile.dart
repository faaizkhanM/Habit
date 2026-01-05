import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/habit.dart';
import '../../../data/providers/habit_provider.dart';
import '../../habits/screens/add_edit_habit_screen.dart';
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
                  if (value == 'edit') {
                     Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddEditHabitScreen(habit: habit),
                      ),
                    );
                  } else if (value == 'delete') {
                     showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text("Delete Habit?", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
                        content: const Text("Are you sure? This will remove all logs and progress."),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                          TextButton(
                            onPressed: () {
                              Provider.of<HabitProvider>(context, listen: false).deleteHabit(habit.id);
                              Navigator.pop(context);
                            },
                            child: const Text("Delete", style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        const Icon(Icons.edit, size: 18, color: Colors.white),
                        const SizedBox(width: 12),
                        Text(
                          "Edit Habit",
                          style: GoogleFonts.inter(color: Colors.white, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                        const SizedBox(width: 12),
                        Text(
                          "Delete",
                          style: GoogleFonts.inter(color: Colors.redAccent, fontSize: 13),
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
