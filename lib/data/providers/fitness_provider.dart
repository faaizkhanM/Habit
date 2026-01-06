import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart'; // Ensure flutter material is here or passed
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

class FitnessProvider with ChangeNotifier {
  StreamSubscription<StepCount>? _stepSubscription;
  StreamSubscription<PedestrianStatus>? _statusSubscription;
  Timer? _demoTimer;
  
  int _todaySteps = 0;
  int _stepsOffset = 0;
  bool _isError = false;
  String _status = 'Initializing...';
  bool _isWalking = false;
  List<int> _weeklySteps = [0, 0, 0, 0, 0, 0, 0];

  int get todaySteps => _todaySteps;
  String get status => _status;
  bool get isWalking => _isWalking;
  List<int> get weeklySteps => _weeklySteps;

  FitnessProvider() {
    _initPedometer();
  }

  Future<void> _initPedometer() async {
    await _loadHistory();

    if (!Platform.isAndroid && !Platform.isIOS) {
      _status = 'Demo Mode (Desktop)';
      _startDemoMode();
      return;
    }

    final status = await Permission.activityRecognition.request();
    
    if (status.isGranted) {
      _startListening();
    } else {
      _status = 'Permission Denied';
      _isError = true;
      notifyListeners();
    }
  }

  // ... (existing _startListening, _onStepCount, etc)

  void _startDemoMode() {
    // Simulate walking on Desktop
    print("Starting Fitness Demo Mode");
    _todaySteps = 1500; // Start with some steps
    notifyListeners();

    _demoTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      final random = Random();
      // 70% chance to be "walking"
      _isWalking = random.nextBool() || random.nextBool(); 
      
      if (_isWalking) {
        _status = 'Walking (Simulated)';
        _todaySteps += 2 + random.nextInt(5); // Add 2-6 steps
      } else {
        _status = 'Stopped (Simulated)';
      }
      notifyListeners();
    });
  }

  void _startListening() {
    // ... (Keep existing implementation)
    _stepSubscription = Pedometer.stepCountStream.listen(
      _onStepCount,
      onError: _onStepCountError,
      cancelOnError: false,
    );
    
    _statusSubscription = Pedometer.pedestrianStatusStream.listen(
      _onPedestrianStatus,
      onError: _onStatusError,
      cancelOnError: false,
    );
  }

  // ... (Rest of existing methods)

  @override
  void dispose() {
    _stepSubscription?.cancel();
    _statusSubscription?.cancel();
    _demoTimer?.cancel();
    super.dispose();
  }


  void _onPedestrianStatus(PedestrianStatus event) {
    _status = event.status;
    _isWalking = event.status == 'walking';
    notifyListeners();
  }

  void _onStatusError(error) {
    _status = 'Status Error: $error';
    notifyListeners();
  }

  Future<void> _onStepCount(StepCount event) async {
    // Pedometer returns steps since BOOT.
    // We need to calculate steps for TODAY.
    // Ideally we store the "boot steps" at midnight.
    
    final box = await Hive.openBox('fitness_data');
    
    // Daily Reset Logic
    final lastDayStr = box.get('last_step_date');
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month}-${now.day}";

    if (lastDayStr != todayStr) {
      // It's a new day!
      // Save yesterday's total to history
      if (lastDayStr != null) {
        // We can't easily know yesterday's exact total unless we tracked it.
        // For simplicity, we just push the current _todaySteps to history before resetting.
         _addToHistory(_todaySteps);
      }
      
      // Reset for today
      // Set offset to current total (starts at 0 for today)
      _stepsOffset = event.steps; 
      box.put('steps_offset', _stepsOffset);
      box.put('last_step_date', todayStr);
      _todaySteps = 0;
    } else {
      // Same day, load offset if we don't have it in memory
      if (_stepsOffset == 0) {
        _stepsOffset = box.get('steps_offset', defaultValue: event.steps);
      }
      
      // Calculate today's steps
      // Calculate today's steps
      _todaySteps = event.steps - _stepsOffset;
      if (_todaySteps < 0) {
        // Reboot happened? Pedometer reset to 0?
        _stepsOffset = 0;
        _todaySteps = event.steps;
        box.put('steps_offset', 0);
      }
      
      // Persist today's steps for restart
      box.put('today_steps', _todaySteps);
    }

    notifyListeners();
  }

  void _onStepCountError(error) {
    _status = 'Step Count Error: $error';
    _isError = true;
    notifyListeners();
    debugPrint(_status);
  }

  Future<void> _loadHistory() async {
    final box = await Hive.openBox('fitness_data');
    _weeklySteps = List<int>.from(box.get('weekly_history', defaultValue: [0, 0, 0, 0, 0, 0, 0]));
    
    // Load persistent state to restore after restart
    _stepsOffset = box.get('steps_offset', defaultValue: 0);
    _todaySteps = box.get('today_steps', defaultValue: 0);
    final lastDayStr = box.get('last_step_date');
    
    // Check if new day while app was closed
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month}-${now.day}";
    
    if (lastDayStr != todayStr && lastDayStr != null) {
       // App was closed overnight
       _addToHistory(_todaySteps); // Save yesterday's steps
       _todaySteps = 0;
       _stepsOffset = 0; // Will be reset on first event
       box.put('today_steps', 0);
       box.put('steps_offset', 0);
       box.put('last_step_date', todayStr);
    }

    notifyListeners();
  }

  Future<void> _addToHistory(int steps) async {
    // Shift history
    _weeklySteps.removeAt(0);
    _weeklySteps.add(steps);
    
    final box = await Hive.openBox('fitness_data');
    box.put('weekly_history', _weeklySteps);
  }


}
