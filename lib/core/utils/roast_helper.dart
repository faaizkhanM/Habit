import 'dart:math';

class RoastHelper {
  static String getRoastName(String name) {
    return '$nameⁱ';
  }

  static String getDailyRoast() {
    final roasts = [
      "You sleep 3 hours? That explains a lot.",
      "Trying to be productive? Cute.",
      "I've seen goldfish with better focus.",
      "Your streak is as fragile as your ego.",
      "Did you actually do something today? Wow.",
      "I'm surprised you even opened the app.",
      "Consistency isn't your strong suit, is it?",
      "Maybe try harder tomorrow. Or not.",
      "You call this progress?",
      "I'd roast you, but life already did.",
    ];
    return roasts[Random().nextInt(roasts.length)];
  }

  static String getHabitRoast(bool isCompleted) {
    if (isCompleted) {
      return "Shocking. You actually did it.";
    } else {
      return "Try not to ruin this streak.";
    }
  }

  static String getRunningQuote() {
    final quotes = [
      "Running: Cheaper than therapy.",
      "Your legs are crying? Good.",
      "Outrun your problems. Literally.",
      "Sweat is just weakness leaving the body.",
      "You're lapping everyone on the couch.",
      "Run like you stole something.",
      "Cardio? More like hard-io.",
      "Running improves cardiovascular health. Boring, but true.",
      "Boosts mood. Lowers stress. Still hurts.",
      "Strengthens bones. Crushes souls.",
    ];
    return quotes[Random().nextInt(quotes.length)];
  }
}
