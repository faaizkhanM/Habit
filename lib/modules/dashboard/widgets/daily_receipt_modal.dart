import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../data/providers/habit_provider.dart';
import '../../../data/models/habit.dart';

class DailyReceiptModal extends StatelessWidget {
  const DailyReceiptModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, provider, _) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        
        // Find habits completed TODAY
        final completedToday = provider.habits.where((h) {
          if (!h.isCompleted) return false;
          if (h.lastCompleted == null) return false;
          final completedDate = DateTime(h.lastCompleted!.year, h.lastCompleted!.month, h.lastCompleted!.day);
          return completedDate.isAtSameMomentAs(today);
        }).toList();

        final totalHabits = provider.habits.where((h) => h.isActive).length;
        final completionRate = totalHabits > 0 ? (completedToday.length / totalHabits) : 0.0;
        
        // Generate Roast
        String title = "DAILY RECEIPT";
        String roast = "You haven't done anything yet. Shocking.";
        if (completedToday.isEmpty && totalHabits > 0) {
           roast = "A total of zero things achieved. Your consistency in doing nothing is inspiring.";
        } else if (completionRate == 1.0) {
           roast = "100% completion? Who are you trying to impress? Go touch grass.";
           title = "OVERACHIEVER RECEIPT";
        } else if (completionRate > 0.5) {
           roast = "Not terrible. I mean, it's not great, but it's not terrible.";
        } else {
           roast = "You did some things. Missed the others. Mediocrity obtained.";
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFFF8F8F8), // Receipt paper color
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Receipt Jagged Top (Visual Flair - Optional, keeping simple for now)
              const Icon(Icons.receipt_long, color: Colors.black54, size: 40),
              const SizedBox(height: 16),
              
              Text(
                title,
                style: GoogleFonts.spaceMono(
                  fontSize: 24, 
                  fontWeight: FontWeight.bold, 
                  color: Colors.black87,
                  letterSpacing: 2,
                ),
              ),
              Text(
                DateFormat('yyyy-MM-dd  HH:mm:ss').format(now),
                style: GoogleFonts.spaceMono(fontSize: 12, color: Colors.black54),
              ),
              
              const SizedBox(height: 24),
              const Divider(color: Colors.black26, thickness: 1, height: 1),
              const SizedBox(height: 24),
              
              if (completedToday.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    "NO ITEMS FOUND",
                    style: GoogleFonts.spaceMono(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black38),
                  ),
                )
              else
                ...completedToday.map((h) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          h.title.toUpperCase(),
                          style: GoogleFonts.spaceMono(fontSize: 14, color: Colors.black87),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        "COMPLETED",
                        style: GoogleFonts.spaceMono(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                    ],
                  ),
                )),
              
              const SizedBox(height: 24),
              const Divider(color: Colors.black26, thickness: 1, height: 1),
              const SizedBox(height: 24),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("TOTAL QTY:", style: GoogleFonts.spaceMono(color: Colors.black87)),
                  Text("${completedToday.length}", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, color: Colors.black87)),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("RATING:", style: GoogleFonts.spaceMono(color: Colors.black87)),
                  Text("${(completionRate * 5).toStringAsFixed(1)}/5.0", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, color: Colors.black87)),
                ],
              ),
              
              const SizedBox(height: 32),
              
              Text(
                "CUSTOMER FEEDBACK:",
                style: GoogleFonts.spaceMono(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
              ),
              const SizedBox(height: 8),
              Container(
                 padding: const EdgeInsets.all(12),
                 decoration: BoxDecoration(
                   border: Border.all(color: Colors.black12),
                   color: Colors.white,
                 ),
                 child: Text(
                   roast.toUpperCase(),
                   textAlign: TextAlign.center,
                   style: GoogleFonts.spaceMono(
                     fontSize: 16, 
                     color: Colors.black, 
                     fontWeight: FontWeight.bold,
                     height: 1.5,
                   ),
                 ),
              ),
              
              const SizedBox(height: 32),
              Text(
                "THANK YOU FOR VISITING\n(PLEASE DO BETTER TOMORROW)",
                textAlign: TextAlign.center,
                style: GoogleFonts.spaceMono(fontSize: 10, color: Colors.black38),
              ),
              
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
