import 'dart:math';

class RoastEngine {
  static String getRoast(int daysMissed) {
    if (daysMissed == 0) {
      return _getRandomSuccessRoast();
    } else if (daysMissed == 1) {
      return "One day missed. I'm not mad, just disappointed.";
    } else if (daysMissed <= 3) {
      return "I've seen sloths move faster than your progress.";
    } else {
      return "I'd roast you, but your streak is already burnt.";
    }
  }

  static String _getRandomSuccessRoast() {
    final roasts = [
      "You actually did it? I'm shocked.",
      "Don't expect a medal for doing the bare minimum.",
      "Wow, you're functional today. Keep it up.",
      "Finally. Was that so hard?",
    ];
    return roasts[Random().nextInt(roasts.length)];
  }

  static String getLoadingRoast() {
    return "Calculating your incompetence...";
  }
}
