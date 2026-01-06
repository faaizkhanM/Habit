import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/reward.dart';
import '../models/user_profile.dart';

class RewardProvider with ChangeNotifier {
  List<Reward> _rewards = [];
  bool _isLoading = true;

  List<Reward> get rewards => _rewards;
  bool get isLoading => _isLoading;

  RewardProvider() {
    _loadRewards();
  }

  Future<void> _loadRewards() async {
    final box = await Hive.openBox<Reward>('rewards');
    _rewards = box.values.toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addReward(String title, double cost, String icon) async {
    final box = await Hive.openBox<Reward>('rewards');
    final newReward = Reward(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      cost: cost,
      icon: icon,
    );
    await box.put(newReward.id, newReward);
    _rewards.add(newReward);
    notifyListeners();
  }

  Future<void> updateReward(Reward reward) async {
    final box = await Hive.openBox<Reward>('rewards');
    await box.put(reward.id, reward);
    final index = _rewards.indexWhere((r) => r.id == reward.id);
    if (index != -1) {
      _rewards[index] = reward;
      notifyListeners();
    }
  }

  Future<void> deleteReward(String id) async {
    final box = await Hive.openBox<Reward>('rewards');
    await box.delete(id);
    _rewards.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  Future<bool> buyReward(Reward reward) async {
    final userBox = await Hive.openBox<UserProfile>('user_profile');
    final user = userBox.values.firstOrNull;

    if (user != null && user.gold >= reward.cost) {
      user.gold -= reward.cost;
      await user.save();
      notifyListeners(); // Refresh UI to show lower gold
      return true;
    }
    return false;
  }
}
