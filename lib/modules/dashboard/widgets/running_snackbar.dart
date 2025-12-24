import 'package:flutter/material.dart';
import 'walking_man_widget.dart';
import 'package:google_fonts/google_fonts.dart';

class RunningSnackBar extends StatelessWidget {
  final String message;
  final VoidCallback? onUndo;

  const RunningSnackBar({
    super.key,
    required this.message,
    this.onUndo,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        height: 80,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              blurRadius: 12,
              color: Colors.black.withValues(alpha: 0.2),
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 50,
              height: 50,
              child: WalkingManWidget(
                size: 50,
                color: Color(0xFF00FF41), // Fitness Green
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white, // Ensure visibility
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (onUndo != null)
              TextButton(
                onPressed: onUndo,
                child: Text(
                  'Undo',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF00FF41), // Matching Green
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
