import 'dart:math';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../../data/models/habit.dart';
import '../../../data/models/habit_log.dart';
import '../../../data/providers/habit_provider.dart';
import '../../../data/providers/global_effects_provider.dart';
import '../widgets/challenge_day_grid.dart';
import '../../dashboard/widgets/habit_tile.dart'; // Reuse front
import '../../dashboard/widgets/hourglass_loader.dart';

class FlipHabitCard extends StatefulWidget {
  final Habit habit;
  const FlipHabitCard({super.key, required this.habit});

  @override
  State<FlipHabitCard> createState() => _FlipHabitCardState();
}

class _FlipHabitCardState extends State<FlipHabitCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFront = true;
  bool _isUploading = false;
  
  // Data for Back Side
  List<HabitLog> _logs = [];
  bool _isLoadingLogs = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() {
    if (_isFront) {
      _controller.forward();
      _loadLogs(); // Load data when flipping to back
    } else {
      _controller.reverse();
    }
    setState(() {
      _isFront = !_isFront;
    });
  }

  Future<void> _loadLogs() async {
    setState(() => _isLoadingLogs = true);
    final provider = Provider.of<HabitProvider>(context, listen: false);
    final logs = await provider.getHabitLogs(widget.habit.id);
    if (mounted) {
      setState(() {
        _logs = logs..sort((a, b) => a.date.compareTo(b.date));
        _isLoadingLogs = false;
      });
    }
  }

  // --- Logic copied/adapted from HabitDetailScreen ---
  Future<void> _handleDayTap(int dayNum) async {
    if (_isUploading) return;
    
    // Capture Messenger
    final messenger = ScaffoldMessenger.of(context);

    // Check if already done today
    if (_logs.isNotEmpty) {
      final lastLog = _logs.last;
      final now = DateTime.now();
      if (lastLog.date.year == now.year && lastLog.date.month == now.month && lastLog.date.day == now.day) {
        // Offer Undo
        final shouldUndo = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Cut Progress?", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
            content: const Text("Do you want to remove today's proof and streaks?"),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
              TextButton(
                onPressed: () => Navigator.pop(context, true), 
                child: const Text("Undo", style: TextStyle(color: Colors.redAccent))
              ),
            ],
          ),
        );

        if (shouldUndo == true) {
          if (!mounted) return;
          final provider = Provider.of<HabitProvider>(context, listen: false);
          await provider.toggleHabit(widget.habit.id); // Toggle off
          setState(() { _logs.removeLast(); }); // Optimistic update or reload
          await _loadLogs();
          messenger.showSnackBar(const SnackBar(content: Text("Progress removed.")));
        } else {
           if (!_isFront) _flip(); 
        }
        return;
      }
    }

    // Pick Image
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      if (!mounted) return;
      setState(() => _isUploading = true);
      
      // 1. Process Image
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

      // 2. Update Provider
      if (!mounted) return;
      final provider = Provider.of<HabitProvider>(context, listen: false);
      await provider.toggleHabit(widget.habit.id);
      await provider.updateLogImage(widget.habit.id, DateTime.now(), finalPath);
      
      // 3. Animation Wait (Hourglass effect handled in UI)
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        setState(() => _isUploading = false);
        await _loadLogs(); // Refresh grid
        
        // Trigger Confetti
        Provider.of<GlobalEffectsProvider>(context, listen: false).triggerConfetti();
        
        messenger.showSnackBar(
           const SnackBar(content: Text("Proof Uploaded! Streak +1 🔥"))
        );
      }
    }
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
    return GestureDetector(
      onTap: _flip, 
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          // 3D Transform
          final angle = _animation.value * pi;
          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.001) // Perspective
            ..rotateY(angle);
            
          return Transform(
            transform: transform,
            alignment: Alignment.center,
            child: angle < pi / 2
                ? HabitTile(habit: widget.habit, onTap: _flip) // Front
                : Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(pi), // Mirror back
                    child: _buildBack(context),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildBack(BuildContext context) {
    if (_isUploading) {
      return Container(
        height: 200, // Match typical tile height or dynamic
        decoration: BoxDecoration(
          color: const Color(0xFF1c1c1e),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF4ECDC4), width: 2),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 50, width: 50, child: HourglassLoader()),
              const SizedBox(height: 16),
              Text("Verifying...", style: GoogleFonts.spaceMono(color: Colors.white70)),
            ],
          ),
        ),
      );
    }

    // Map logs for Grid
    final Map<int, String?> completedDays = {};
    for (int i = 0; i < _logs.length; i++) {
      if (i < 66) completedDays[i + 1] = _logs[i].imagePath;
    }

    return Container(
      // Height constraint to match typical tile, or let it grow?
      // GridView inside requires constraints.
      // Let's perform a constrained box.
      constraints: const BoxConstraints(minHeight: 180),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1c1c1e),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white12),
        boxShadow: [
           BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))
        ]
      ),
      child: _isLoadingLogs 
          ? const Center(child: CircularProgressIndicator())
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Day ${widget.habit.streak + 1}", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, fontSize: 16)),
                    const Icon(Icons.flip_camera_android, size: 16, color: Colors.grey), // Flip icon hint
                  ],
                ),
                const SizedBox(height: 12),
                // Mini Grid (Show only a subset? Or full 66 small?)
                // 66 items might be too tall for a card on dashboard.
                // Let's show "Current Row" or just a smaller grid.
                // ChallengeDayGrid is scrollable? No, existing one is shrinkwrap.
                // If 66 items, it will be very tall.
                // Let's Wrap it in a SizedBox with scroll or just show specific days.
                // For "Journey", let's show the full grid but maybe smaller? as requested "66 images should be placed".
                // We'll let it expand naturally. StaggeredGrid in dashboard handles height.
                ChallengeDayGrid(
                  totalDays: 66,
                  currentStreak: widget.habit.streak,
                  completedDays: completedDays,
                  onDayTap: (day) => _handleDayTap(day),
                  imageProviderBuilder: _getImageProvider,
                ),
              ],
            ),
    );
  }
}
