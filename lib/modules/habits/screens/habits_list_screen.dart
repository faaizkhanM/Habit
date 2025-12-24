import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HabitsListScreen extends StatelessWidget {
  const HabitsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("All Habits", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
      ),
      body: Center(
        child: Text(
          "Habits List Coming Soon",
          style: GoogleFonts.spaceMono(color: Colors.grey),
        ),
      ),
    );
  }
}
