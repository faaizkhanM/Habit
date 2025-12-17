import 'dart:math';
import '../models/user_profile.dart';
import '../models/habit.dart';

class RpgService {
  static const double _baseXp = 10.0;
  static const double _baseGold = 1.0;
  static const double _baseDamage = 5.0; // Reduced base damage
  
  // XP Calculation
  static double calculateXpGain(int difficulty) {
    // Difficulty: 0 (Easy), 1 (Medium), 2 (Hard)
    // Map to 1, 1.5, 2
    double multiplier = 1.0 + (difficulty * 0.5);
    return _baseXp * multiplier;
  }

  // Gold Calculation (Randomised)
  static double calculateGoldGain(int difficulty) {
    double multiplier = 1.0 + (difficulty * 0.5);
    double variation = Random().nextDouble() * 0.4 + 0.8; // 0.8 to 1.2
    return _baseGold * multiplier * variation;
  }

  // Damage Calculation
  static double calculateDamage(int difficulty) {
     double multiplier = 1.0 + (difficulty * 0.5);
     return _baseDamage * multiplier;
  }

  // Max XP for next level
  static double calculateMaxXp(int level) {
    // Diff curve: 100, 230, 396...
    return (100.0 * pow(level, 1.2)).roundToDouble();
  }

  // Process Completion
  static String processHabitCompletion(UserProfile user, Habit habit) {
    double xpGain = calculateXpGain(habit.difficulty);
    double goldGain = calculateGoldGain(habit.difficulty);

    user.xp += xpGain;
    user.gold += goldGain;

    String feedback = "+${xpGain.toInt()} XP  +${goldGain.toStringAsFixed(1)} Gold";

    // Level Up Check
    double requiredXp = calculateMaxXp(user.level);
    if (user.xp >= requiredXp) {
      user.level++;
      user.xp -= requiredXp; // Carry over overflow
      user.hp = user.maxHp;   // Heal on level up
      feedback += "\nLEVEL UP! You are now level ${user.level}!";
    }

    user.save(); // Save changes to Hive
    return feedback;
  }

  // Process Undo
  static void processHabitUndo(UserProfile user, Habit habit) {
    double xpGain = calculateXpGain(habit.difficulty);
    double goldGain = calculateGoldGain(habit.difficulty); // Approximation since we randomised
    // We can't know exact rand val unless stored. We will deduct mean value to discourage farming.
    // Or just deduct calculated base.
    
    user.xp = max(0, user.xp - xpGain);
    user.gold = max(0, user.gold - goldGain);
    user.save();
  }

  // Process Damage (Missed Daily)
  static String processDamage(UserProfile user, int difficulty) {
    double damage = calculateDamage(difficulty);
    user.hp = max(0, user.hp - damage);
    
    String feedback = "-${damage.toInt()} HP";

    if (user.hp <= 0) {
      // Death Logic
      user.level = max(1, user.level - 1);
      user.xp = 0;
      user.hp = user.maxHp; // Resurrect
      user.gold = 0; // Lose gold? Maybe half. Let's start with all for harshness or 0.
      feedback = "You Fainted! Lost a level and gold.";
    }

    user.save();
    return feedback;
  }
  
  static String getLevelTitle(int level) {
     if (level < 5) return "Novice";
     if (level < 10) return "Apprentice";
     if (level < 20) return "Journeyman";
     if (level < 50) return "Expert";
     return "Master";
  }
}
