import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/models/settings.dart';
import '../../../data/providers/habit_provider.dart';
import '../../../core/utils/habit_suggester.dart';

class OnboardingSummaryModal extends StatelessWidget {
  const OnboardingSummaryModal({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<UserProfile>('user_profile').listenable(),
      builder: (context, Box<UserProfile> box, _) {
        final user = box.values.firstOrNull;
        if (user == null) return const SizedBox.shrink();

        final suggestions = HabitSuggester.getSuggestions(user);
        
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFFF0F0F0), // Medical Chart / Receipt color
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.medical_services_outlined, size: 48, color: Colors.black87),
              const SizedBox(height: 16),
              Text(
                "PATIENT CHART",
                textAlign: TextAlign.center,
                style: GoogleFonts.spaceMono(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 24),
              
              // Patient Info
              _buildRow("NAME:", user.name.toUpperCase()),
              _buildRow("CLASS:", user.classType.toUpperCase()),
              _buildRow("STATUS:", "CRITICAL (NEEDS HABITS)"),
              
              const SizedBox(height: 24),
              const Divider(color: Colors.black26),
              const SizedBox(height: 16),
              
              Text(
                "DIAGNOSIS:",
                style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, color: Colors.black54),
              ),
              const SizedBox(height: 8),
              Text(
                "Subject exhibits lack of discipline. Interventions recommended immediately to prevent further mediocrity.",
                style: GoogleFonts.spaceMono(fontSize: 12, color: Colors.black87),
              ),
              
              const SizedBox(height: 24),
              Text(
                "SUGGESTED TREATMENT:",
                style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, color: Colors.black54),
              ),
              const SizedBox(height: 16),
              
              // Suggestions List
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: suggestions.map((s) => _buildSuggestionCard(context, s)).toList(),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  // Mark as seen
                  final settingsBox = Hive.box<Settings>('settings');
                  final currentSettings = settingsBox.get('current') ?? Settings();
                  
                  // Create new settings object since fields are final
                  final newSettings = Settings(
                   personalityMode: currentSettings.personalityMode,
                   showHiddenRoast: currentSettings.showHiddenRoast,
                   languageCode: currentSettings.languageCode,
                   isDarkMode: currentSettings.isDarkMode,
                   notificationsEnabled: currentSettings.notificationsEnabled,
                   hasSeenOnboardingSummary: true,
                  );
                  
                  await settingsBox.put('current', newSettings);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  "ACCEPT TREATMENT", 
                  style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.spaceMono(color: Colors.black54)),
          Text(value, style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildSuggestionCard(BuildContext context, Map<String, String> suggestion) {
    final color = Color(int.parse(suggestion['color']!));
    final icon = IconData(int.parse(suggestion['icon']!), fontFamily: 'MaterialIcons');
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suggestion['title']!, 
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.black87)
                ),
                Text(
                  suggestion['description']!, 
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.black54),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.black87),
            onPressed: () {
               context.read<HabitProvider>().addHabit(suggestion['title']!, suggestion['description']!);
               ScaffoldMessenger.of(context).showSnackBar(
                 SnackBar(content: Text("Added prescription: ${suggestion['title']}")),
               );
            },
          ),
        ],
      ),
    );
  }
}
