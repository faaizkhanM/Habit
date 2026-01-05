import '../../../data/models/habit.dart';

class SuggestedHabits {
  static final List<Habit> starterPack = [
    Habit(
      id: 'template_water',
      title: 'Hydrate 💧',
      description: 'Drink 8 glasses of water daily.',
      createdAt: DateTime.now(),
      icon: '57525', // Icons.water_drop as String
      colorHex: 'FF2196F3', // Color as String
      difficulty: 1, // Easy
      frequency: 'daily',
    ),
    Habit(
      id: 'template_read',
      title: 'Read 📖',
      description: 'Read 10 pages of a book.',
      createdAt: DateTime.now(),
      icon: '57448', // Icons.menu_book
      colorHex: 'FF795548',
      difficulty: 2, // Medium
      frequency: 'daily',
    ),
    Habit(
      id: 'template_meditate',
      title: 'Meditate 🧘',
      description: '10 mins of mindfulness.',
      createdAt: DateTime.now(),
      icon: '59520', // Icons.self_improvement
      colorHex: 'FF9C27B0',
      difficulty: 1, // Easy
      frequency: 'daily',
    ),
    Habit(
      id: 'template_code',
      title: 'Code 💻',
      description: 'Write code for at least 1 hour.',
      createdAt: DateTime.now(),
      icon: '57680', // Icons.computer
      colorHex: 'FF4CAF50',
      difficulty: 3, // Hard
      frequency: 'daily',
    ),
    Habit(
      id: 'template_run',
      title: 'Run 🏃',
      description: 'Go for a 3km run.',
      createdAt: DateTime.now(),
      icon: '59387', // Icons.directions_run
      colorHex: 'FFFF5722',
      difficulty: 3, // Hard
      frequency: 'daily',
    ),
  ];
}
