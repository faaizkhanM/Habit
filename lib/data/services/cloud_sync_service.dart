import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_profile.dart';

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
}
