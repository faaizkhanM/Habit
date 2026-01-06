import 'package:flutter/material.dart';

class GlobalEffectsProvider extends ChangeNotifier {
  bool _shouldPlayConfetti = false;
  bool get shouldPlayConfetti => _shouldPlayConfetti;

  void triggerConfetti() {
    _shouldPlayConfetti = true;
    notifyListeners();

    // Reset after a short delay so it can be triggered again
    // The UI (ConfettiWidget) handles the actual animation duration
    Future.delayed(const Duration(milliseconds: 100), () {
      _shouldPlayConfetti = false;
      notifyListeners();
    });
  }
}
