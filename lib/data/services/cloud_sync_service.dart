import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_profile.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';

class CloudSyncService {
  final SupabaseClient _client = Supabase.instance.client;
  
  // Sync Profile: Local -> Cloud
  Future<void> uploadProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    final box = Hive.box<UserProfile>('user_profile');
    try {
      final profile = box.values.firstWhere((p) => p.userId == user.id);
      
      final data = {
        'id': user.id, // Supabase Auth ID references profiles.id
        'name': profile.name,
        'age': profile.age,
        'sleep_hours': profile.sleepHours,
        'weight_kg': profile.weightKg,
        'height_cm': profile.heightCm,
        'allergies': profile.allergies,
        'weak_points': profile.weakPoints,
        'hp': profile.hp,
        'max_hp': profile.maxHp,
        'xp': profile.xp,
        'level': profile.level,
        'gold': profile.gold,
        'class_type': profile.classType,
        'updated_at': DateTime.now().toIso8601String(),
      };

      await _client.from('profiles').upsert(data);
    } catch (e) {
      // Profile might not exist locally yet
      print("Sync Upload Error: $e");
    }
  }

  // Sync Profile: Cloud -> Local
  // Returns true if profile was found and downloaded
  Future<bool> downloadProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return false;

    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (response == null) return false;

      final data = response;
      final box = await Hive.openBox<UserProfile>('user_profile');
      
      // Check if exists locally
      UserProfile? localProfile;
      try {
        localProfile = box.values.firstWhere((p) => p.userId == user.id);
      } catch (_) {}

      final newProfile = UserProfile(
        userId: user.id,
        name: data['name'] ?? 'Adventurer',
        age: data['age'] ?? 0,
        sleepHours: (data['sleep_hours'] as num?)?.toDouble() ?? 0.0,
        weightKg: (data['weight_kg'] as num?)?.toDouble() ?? 0.0,
        heightCm: (data['height_cm'] as num?)?.toDouble() ?? 0.0,
        allergies: List<String>.from(data['allergies'] ?? []),
        weakPoints: List<String>.from(data['weak_points'] ?? []),
        languageCode: 'en',
        createdAt: DateTime.parse(data['created_at'] ?? DateTime.now().toIso8601String()),
        hp: (data['hp'] as num?)?.toDouble() ?? 50.0,
        maxHp: (data['max_hp'] as num?)?.toDouble() ?? 50.0,
        xp: (data['xp'] as num?)?.toDouble() ?? 0.0,
        level: data['level'] ?? 1,
        gold: (data['gold'] as num?)?.toDouble() ?? 0.0,
        classType: data['class_type'] ?? 'Human',
      );

      if (localProfile != null) {
        // Update existing Key
        await box.put(localProfile.key, newProfile);
      } else {
        // Add new
        await box.add(newProfile);
      }
      return true;
    } catch (e) {
      print("Sync Download Error: $e");
      return false;
    }
  }
  // Sync Habits: Local <-> Cloud
  Future<void> syncHabits() async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    final box = await Hive.openBox<Habit>('habits');
    
    // 1. Upload Local -> Cloud
    // We only upload active ones or all? Let's upload all.
    // Ideally we should track 'last_updated' to only sync changes, but for now full sync is safer for MVP.
    final localHabits = box.values.toList();
    if (localHabits.isNotEmpty) {
      final List<Map<String, dynamic>> upsertData = localHabits.map((h) => {
        'id': h.id,
        'user_id': user.id,
        'title': h.title,
        'description': h.description,
        'streak': h.streak,
        'icon': h.icon,
        'color_hex': h.colorHex,
        'frequency': h.frequency,
        'created_at': h.createdAt.toIso8601String(),
        'is_active': h.isActive,
      }).toList();

      try {
        await _client.from('habits').upsert(upsertData);
      } catch (e) {
        print("Habit Upload Error: $e");
      }
    }

    // 2. Download Cloud -> Local
    try {
      final response = await _client.from('habits').select().eq('user_id', user.id);
      final List<dynamic> cloudHabits = response as List<dynamic>;

      for (var data in cloudHabits) {
        final habit = Habit(
          id: data['id'],
          title: data['title'],
          description: data['description'] ?? '',
          createdAt: DateTime.parse(data['created_at']),
          streak: data['streak'] ?? 0,
          icon: data['icon'] ?? '📝',
          colorHex: data['color_hex'] ?? 'FF4ECDC4',
          frequency: data['frequency'] ?? 'daily',
          isActive: data['is_active'] ?? true,
          userId: user.id,
        );
        
        // Preserve local runtime state like 'isCompleted' which isn't in DB?
        // Actually DB doesn't track 'isCompleted' for TODAY (that's in logs).
        // So we just overwrite the config.
        await box.put(habit.id, habit);
      }
    } catch (e) {
      print("Habit Download Error: $e");
    }
  }

  // Sync Logs: Local <-> Cloud
  Future<void> syncLogs() async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    
    final box = await Hive.openBox<HabitLog>('habit_logs');
    
    // 1. Upload Local
    final localLogs = box.values.toList();
    if (localLogs.isNotEmpty) {
      final List<Map<String, dynamic>> upsertData = localLogs.map((l) => {
        'id': l.id,
        'user_id': user.id,
        'habit_id': l.habitId,
        'date': l.date.toIso8601String(),
        'is_completed': l.isCompleted,
        'image_path': l.imagePath,
      }).toList();

      try {
        // Upsert in chunks if too many? For now just try all.
        await _client.from('habit_logs').upsert(upsertData);
      } catch (e) {
        print("Log Upload Error: $e");
      }
    }

    // 2. Download Cloud
    try {
      final response = await _client.from('habit_logs').select().eq('user_id', user.id);
       final List<dynamic> cloudLogs = response as List<dynamic>;
       
       for (var data in cloudLogs) {
         final log = HabitLog(
           id: data['id'],
           habitId: data['habit_id'],
           date: DateTime.parse(data['date']),
           isCompleted: data['is_completed'] ?? false,
           imagePath: data['image_path'],
           userId: user.id,
         );
         await box.put(log.id, log);
       }
    } catch (e) {
      print("Log Download Error: $e");
    }
  }

  Future<void> syncAll() async {
    if (_client.auth.currentUser == null) {
      throw Exception("You must be logged in to sync!");
    }
    
    await uploadProfile();
    await downloadProfile();
    await syncHabits();
    await syncLogs();
  }
}
