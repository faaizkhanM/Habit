import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:projectapp/data/providers/habit_provider.dart';
import 'package:projectapp/data/models/habit.dart';
import 'package:projectapp/data/models/habit_log.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:projectapp/modules/habits/screens/add_edit_habit_screen.dart';
import 'package:projectapp/modules/habits/widgets/challenge_day_grid.dart';
import 'package:projectapp/modules/dashboard/widgets/hourglass_loader.dart';

class HabitDetailScreen extends StatefulWidget {
  final Habit habit;
  const HabitDetailScreen({super.key, required this.habit});

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  List<HabitLog> _logs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final provider = Provider.of<HabitProvider>(context, listen: false);
    final logs = await provider.getHabitLogs(widget.habit.id);
    if(mounted) {
      setState(() {
        _logs = logs..sort((a, b) => a.date.compareTo(b.date)); // Oldest to newest for day mapping
        _isLoading = false;
      });
    }
  }

  // --- Image Handling Helpers ---
  Future<void> _handleDayClickover(int dayNum) async {
    // Current day logic: Is today the day to complete?
    // For simplicity, we assume "Day 1" is the first completion, etc.
    // The "Today" aspect: We can restricted to completing only 1 per day, 
    // or allow multiple uploads for backfilling? 
    // The user said "stay committed for 66 days", implying one a day.
    
    // Check if we already did today (last log is today)
    if (_logs.isNotEmpty) {
      final lastLog = _logs.last;
      final now = DateTime.now();
      if (lastLog.date.year == now.year && lastLog.date.month == now.month && lastLog.date.day == now.day) {
        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text("You already completed today's challenge! Come back tomorrow."))
        );
        return;
      }
    }

    // Launch Custom Experience
    await showDialog(
      context: context,
      barrierDismissible: false, // Force flow
      builder: (context) => _buildCompletionDialog(dayNum),
    );
  }

  Widget _buildCompletionDialog(int dayNum) {
    bool uploading = false;
    return StatefulBuilder(
      builder: (context, setState) {
         return AlertDialog(
           backgroundColor: const Color(0xFF1c1c1e),
           content: Column(
             mainAxisSize: MainAxisSize.min,
             children: [
                Text("Day $dayNum", style: GoogleFonts.spaceMono(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                if (uploading) ...[
                   const SizedBox(height: 20, width: 20),
                   const Text("Uploading Proof...", style: TextStyle(color: Colors.white54)),
                   const SizedBox(height: 20),
                   SizedBox(
                     height: 100,
                     child: HourglassLoader(
                       onCompleted: () async {
                         Navigator.pop(context); // Close dialog
                         await _loadLogs(); // Refresh grid
                         ScaffoldMessenger.of(context).showSnackBar(
                           const SnackBar(content: Text("Day Completed! Streak +1 🔥")),
                         );
                       },
                     ),
                   ),
                ] else ...[
                   Text("Stay committed. 66 Days.", style: GoogleFonts.inter(color: Colors.white70)),
                   const SizedBox(height: 24),
                   ElevatedButton.icon(
                     onPressed: () async {
                       // Pick Image Flow
                       final picker = ImagePicker();
                       final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                       if (image != null) {
                           setState(() => uploading = true);
                           await _saveImage(image);
                       }
                     },
                     icon: const Icon(Icons.camera_alt),
                     label: const Text("Upload Proof"),
                     style: ElevatedButton.styleFrom(
                       backgroundColor: const Color(0xFF4ECDC4),
                       foregroundColor: Colors.black,
                     ),
                   )
                ]
             ],
           ),
         );
      }
    );
  }

  Future<void> _saveImage(XFile image) async {
    String finalPath;
    if (kIsWeb) {
      final bytes = await image.readAsBytes();
      final base64Image = base64Encode(bytes);
      finalPath = 'data:image/jpeg;base64,$base64Image'; 
    } else {
      final directory = await getApplicationDocumentsDirectory();
      final name = 'habit_${widget.habit.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      finalPath = '${directory.path}/$name';
      await File(image.path).copy(finalPath);
    }
    
    // Mark done
    final provider = Provider.of<HabitProvider>(context, listen: false);
    // Add log implicitly via toggle? Or manual add.
    // Provider.toggleHabit uses "Today" logic.
    // Ideally we force "True" for today with image.
    // Current toggleHabit doesn't accept image path directly.
    // We strictly use: toggle to true, then update image.
    
    await provider.toggleHabit(widget.habit.id); // Ensures log creation
    await provider.updateLogImage(widget.habit.id, DateTime.now(), finalPath);
  }

  ImageProvider _getImageProvider(String path) {
    if (path.startsWith('data:image')) {
       final split = path.split(',');
       if (split.length > 1) {
          return MemoryImage(base64Decode(split[1]));
       }
       return MemoryImage(base64Decode(path));
    }
    return FileImage(File(path));
  }

  @override
  Widget build(BuildContext context) {
    // Map logs to Day Index (1 to 66)
    // Assuming strictly linear: 1st log = Day 1, 2nd log = Day 2...
    final Map<int, String?> completedDays = {};
    for (int i = 0; i < _logs.length; i++) {
      if (i < 66) {
        completedDays[i + 1] = _logs[i].imagePath;
      }
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.habit.title, style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
               Navigator.push(
                context, 
                MaterialPageRoute(builder: (_) => AddEditHabitScreen(habit: widget.habit))
              ).then((_) {
                setState(() {}); // Refresh if title changed
              });
            },
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   // Header Stats
                   Container(
                     padding: const EdgeInsets.all(24),
                     decoration: BoxDecoration(
                       color: Theme.of(context).cardColor,
                       borderRadius: BorderRadius.circular(24),
                       border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                     ),
                     child: Row(
                       mainAxisAlignment: MainAxisAlignment.spaceAround,
                       children: [
                         Column(children: [
                            Text("The Rule of 66", style: GoogleFonts.spaceMono(color: Colors.grey, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text("${_logs.length}/66", style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                         ]),
                       ],
                     ),
                   ),
                   const SizedBox(height: 32),
                   Text("Your Journey", style: GoogleFonts.spaceMono(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white70)),
                   const SizedBox(height: 16),
                   
                   // The Grid
                   ChallengeDayGrid(
                     totalDays: 66,
                     currentStreak: widget.habit.streak,
                     completedDays: completedDays,
                     onDayTap: (day) => _handleDayClickover(day),
                     imageProviderBuilder: _getImageProvider,
                   ),
                   
                   const SizedBox(height: 80),
                ],
              ),
            ),
          ),
    );
  }
}
