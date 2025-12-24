import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:projectapp/data/providers/habit_provider.dart';
import 'package:projectapp/data/models/habit.dart';
import 'package:projectapp/data/models/habit_log.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:projectapp/modules/habits/screens/add_edit_habit_screen.dart';
import '../widgets/streak_gallery_carousel.dart';
import '../widgets/habit_gallery_folder.dart';
import '../widgets/habit_gallery_folder.dart';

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
        _logs = logs..sort((a, b) => b.date.compareTo(a.date)); // Newest first
        _isLoading = false;
      });
    }
  }

  Future<void> _pickImage(DateTime date) async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      String finalPath;
      
      if (kIsWeb) {
        // Web: Store as Base64
        final bytes = await image.readAsBytes();
        final base64Image = base64Encode(bytes);
        finalPath = 'data:image/jpeg;base64,$base64Image'; 
      } else {
        // Mobile: Store file path
        final directory = await getApplicationDocumentsDirectory();
        final name = 'habit_${widget.habit.id}_${date.millisecondsSinceEpoch}.jpg';
        finalPath = '${directory.path}/$name';
        await File(image.path).copy(finalPath);
      }
      
      final provider = Provider.of<HabitProvider>(context, listen: false);
      await provider.updateLogImage(widget.habit.id, date, finalPath);
      await _loadLogs(); // Refresh
    }
  }
  
  ImageProvider _getImageProvider(String path) {
    if (path.startsWith('data:image')) {
       final split = path.split(',');
       if (split.length > 1) {
          return MemoryImage(base64Decode(split[1]));
       }
       return MemoryImage(base64Decode(path)); // Fallback
    }
    return FileImage(File(path));
  }

  @override
  Widget build(BuildContext context) {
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
      body: Consumer<HabitProvider>(
         builder: (context, provider, child) {
           return SingleChildScrollView(
             child: Padding(
               padding: const EdgeInsets.all(16.0),
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   // Stats Card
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
                         _buildStat(context, "🔥 Current", "${widget.habit.streak} Days"),
                         _buildStat(context, "💎 Total", "${_logs.length} Days"), 
                       ],
                     ),
                   ),
                   const SizedBox(height: 32),
                   
                   // Folder Widget
                   if (!_isLoading)
                      Center(
                        child: HabitGalleryFolder(
                          label: "PROOF",
                          child: SizedBox(
                            height: 400, // Explicit height for Carousel inside folder
                            child: StreakGalleryCarousel(
                              logs: _logs,
                              onAddPhoto: (date) => _pickImage(date),
                              onDeletePhoto: (log) => _confirmDelete(context, log.date),
                              onViewPhoto: (path) => _showFullImage(context, path, DateTime.now()),
                            ),
                          ),
                        ),
                      )
                   else
                      const Center(child: CircularProgressIndicator()),
                   
                   const SizedBox(height: 100),
                 ],
               ),
             ),
           );
          }
       ),

    );
  }

  Widget _buildStat(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  void _showFullImage(BuildContext context, String path, DateTime date) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () {
               _confirmDelete(context, date).then((confirmed) {
                  if (confirmed == true) {
                    Navigator.pop(context); // Close viewer if deleted
                  }
               });
            },
          )
        ],
      ),
      body: Center(
        child: Hero(
          tag: path,
          child: Image(image: _getImageProvider(path)),
        ),
      ),
    )));
  }
  
  Future<bool?> _confirmDelete(BuildContext context, DateTime date) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1c1c1e),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Delete Proof", style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to delete this streak image?", style: GoogleFonts.inter(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
               final provider = Provider.of<HabitProvider>(context, listen: false);
               await provider.updateLogImage(widget.habit.id, date, null);
               if(mounted) await _loadLogs();
               Navigator.pop(context, true);
            },
            child: Text("Delete", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
