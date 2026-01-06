import 'package:projectapp/data/models/user_profile.dart';

class HabitSuggester {
  static List<Map<String, String>> getSuggestions(UserProfile profile) {
    final List<Map<String, String>> suggestions = [];

    // 1. Sleep Analysis
    if (profile.sleepHours < 7) {
      suggestions.add({
        'title': 'Fix Your Sleep',
        'description': 'You sleep like a bat. Go to bed by 11 PM.',
        'icon': '0xe318', // Bedtime icon
        'color': '0xFF673AB7', // Deep Purple
      });
    }

    // 2. BMI / Weight Check (Rough Estimate)
    // BMI = kg / m^2
    final heightM = profile.heightCm / 100;
    if (heightM > 0) {
      final bmi = profile.weightKg / (heightM * heightM);
      if (bmi > 25) {
        suggestions.add({
          'title': 'Daily Walk',
          'description': 'Gravity is winning. Walk 30 mins daily.',
          'icon': '0xe566', // Directions Run
          'color': '0xFFFF5722', // Deep Orange
        });
        suggestions.add({
          'title': 'No Sugar',
          'description': 'Cut the sweets. You are sweet enough.',
          'icon': '0xe84f', // No Food
          'color': '0xFFF44336', // Red
        });
      }
    }

    // 3. Weak Points Analysis
    final weakPoints = profile.weakPoints.map((e) => e.toLowerCase()).toList();
    if (weakPoints.any((w) => w.contains('back') || w.contains('neck') || w.contains('spine'))) {
       suggestions.add({
        'title': 'Posture Check',
        'description': 'Sit up straight. You look like a shrimp.',
        'icon': '0xeb48', // Accessibility New
        'color': '0xFF2196F3', // Blue
      });
      suggestions.add({
        'title': 'Morning Stretch',
        'description': 'Oil the rusty joints.',
        'icon': '0xeb4b', // Self Improvement
        'color': '0xFF00BCD4', // Cyan
      });
    }
    
    // 4. General / Default
    if (suggestions.isEmpty) {
       suggestions.add({
        'title': 'Hydrate',
        'description': 'You are 70% water. Don\'t dry out.',
        'icon': '0xe949', // Water Drop
        'color': '0xFF2196F3',
      });
    }

    return suggestions;
  }
}
