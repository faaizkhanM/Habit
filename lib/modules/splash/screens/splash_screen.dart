import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../data/models/user_profile.dart';
import '../../dashboard/screens/dashboard_screen.dart';
import '../../onboarding/screens/welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  bool _showHabit = false;
  bool _isGlitching = false;
  late Timer _glitchTimer;
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 50),
    );

    // Sequence:
    // 0s: Show "Habit" (Clean)
    // 2s: Start Glitch
    // 2.5s: Show "Habit"
    // 4s: Navigate

    Timer(const Duration(seconds: 2), () {
      setState(() {
        _isGlitching = true;
      });
      _startGlitchEffect();
    });

    Timer(const Duration(milliseconds: 2500), () {
      setState(() {
        _showHabit = true;
        _isGlitching = false;
      });
      _shakeController.stop();
    });

    Timer(const Duration(seconds: 4), () async {
      final userProfileBox = Hive.box<UserProfile>('user_profile');
      final hasProfile = userProfileBox.isNotEmpty;
      
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => 
              hasProfile ? const DashboardScreen() : const WelcomeScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });
  }

  void _startGlitchEffect() {
    _glitchTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_shakeController.status == AnimationStatus.completed) {
        _shakeController.reverse();
      } else {
        _shakeController.forward();
      }
      setState(() {}); // Trigger rebuild for random offsets
    });
  }

  @override
  void dispose() {
    _glitchTimer.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Start dark for impact
      body: Center(
        child: _isGlitching ? _buildGlitchText() : _buildCleanText(),
      ),
    );
  }

  Widget _buildCleanText() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _showHabit ? "Habit." : "Habit.",
          style: GoogleFonts.spaceMono(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: _showHabit ? const Color(0xFFBB86FC) : Colors.white, // Purple for Habit
          ),
        ),
        if (_showHabit) ...[
          const SizedBox(height: 16),
          Text(
            "Insult is the best form of motivation.",
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.white70,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGlitchText() {
    final random = Random();
    final offsetX = random.nextDouble() * 10 - 5;
    final offsetY = random.nextDouble() * 10 - 5;

    return Stack(
      children: [
        Transform.translate(
          offset: Offset(offsetX, offsetY),
          child: Text(
            "Habit.",
            style: GoogleFonts.spaceMono(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFFF004D).withValues(alpha: 0.8), // Red
            ),
          ),
        ),
        Transform.translate(
          offset: Offset(-offsetX, -offsetY),
          child: Text(
            "Habit.",
            style: GoogleFonts.spaceMono(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF00FF41).withValues(alpha: 0.8), // Green
            ),
          ),
        ),
        Text(
          "Habit.",
          style: GoogleFonts.spaceMono(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        if (_showHabit)
          Positioned(
            bottom: -40,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                "Insult is the best form of motivation.",
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: Colors.white70,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
