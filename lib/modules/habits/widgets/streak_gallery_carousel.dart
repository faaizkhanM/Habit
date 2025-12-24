import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../data/models/habit_log.dart';
import 'dart:io';
import 'dart:convert';

class StreakGalleryCarousel extends StatefulWidget {
  final List<HabitLog> logs;
  final Function(DateTime) onAddPhoto;
  final Function(HabitLog) onDeletePhoto;
  final Function(String) onViewPhoto;

  const StreakGalleryCarousel({
    super.key,
    required this.logs,
    required this.onAddPhoto,
    required this.onDeletePhoto,
    required this.onViewPhoto,
  });

  @override
  State<StreakGalleryCarousel> createState() => _StreakGalleryCarouselState();
}

class _StreakGalleryCarouselState extends State<StreakGalleryCarousel> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.75, initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.logs.isEmpty) {
      return Center(
        child: Text(
          "Complete habits to build your gallery!",
          style: GoogleFonts.inter(color: Colors.grey),
        ),
      );
    }

    return SizedBox(
      height: 400, // Fixed height for carousel
      child: PageView.builder(
        controller: _pageController,
        itemCount: widget.logs.length,
        onPageChanged: (int index) {
          setState(() {
            _currentPage = index;
          });
        },
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          return AnimatedBuilder(
            animation: _pageController,
            builder: (context, child) {
              double value = 1.0;
              if (_pageController.position.haveDimensions) {
                value = _pageController.page! - index;
                value = (1 - (value.abs() * 0.3)).clamp(0.0, 1.0);
              } else {
                value = (index == _currentPage) ? 1.0 : 0.7;
              }
              
              final curve = Curves.easeOut.transform(value);

              return Center(
                child: SizedBox(
                  height: curve * 400,
                  width: curve * 300,
                  child: child,
                ),
              );
            },
            child: _buildGalleryItem(widget.logs[index]),
          );
        },
      ),
    );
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

  Widget _buildGalleryItem(HabitLog log) {
    final hasImage = log.imagePath != null && log.imagePath!.isNotEmpty;
    final dateStr = DateFormat('MMM d').format(log.date);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
      // ... same decoration
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: hasImage ? 0.3 : 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background / Image
          if (hasImage)
            GestureDetector(
              onTap: () => widget.onViewPhoto(log.imagePath!),
              child: Hero(
                tag: log.imagePath!,
                child: Image(
                  image: _getImageProvider(log.imagePath!),
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    color: Colors.grey[900],
                    child: const Icon(Icons.broken_image, color: Colors.white54),
                  ),
                ),
              ),
            )
          else
            Container(
              color: Colors.grey.withValues(alpha: 0.1),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_library_outlined, size: 48, color: Theme.of(context).primaryColor.withValues(alpha: 0.5)),
                ],
              ),
            ),

          // Gradient Overlay (Bottom)
          if (hasImage)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 100,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
                ),
              ),
            ),
          ),

          // Date Label (Top Left)
          Positioned(
            top: 20,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white12),
              ),
              child: Text(
                dateStr,
                style: GoogleFonts.spaceMono(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // Action Button (Center or Top Right)
          if (!hasImage)
             Center(
               child: GestureDetector(
                 onTap: () => widget.onAddPhoto(log.date),
                 child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                         BoxShadow(
                           color: Theme.of(context).primaryColor.withValues(alpha: 0.4),
                           blurRadius: 15,
                           spreadRadius: 2,
                         )
                      ]
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 32),
                 ),
               ),
             )
          else 
             Positioned(
               top: 20,
               right: 20,
               child: GestureDetector(
                 onTap: () => widget.onDeletePhoto(log),
                 child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.delete_outline, color: Colors.white, size: 20),
                 ),
               ),
             ),
        ],
      ),
    );
  }
}
