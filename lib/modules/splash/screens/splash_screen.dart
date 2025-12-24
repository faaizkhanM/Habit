import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../data/models/user_profile.dart';
import '../../../../core/animations/circular_reveal_route.dart';
import '../../dashboard/screens/dashboard_screen.dart';
import '../../dashboard/screens/main_scaffold.dart';
import '../../onboarding/screens/welcome_screen.dart';
import '../../onboarding/screens/onboarding_questionnaire.dart';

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



// ... (inside Timer callback)
    Timer(const Duration(seconds: 4), () async {
      final session = Supabase.instance.client.auth.currentSession;
      final userProfileBox = Hive.box<UserProfile>('user_profile');
      
      bool hasProfile = false;
      if (session != null) {
          hasProfile = userProfileBox.values.any((p) => p.userId == session.user.id);
      }
      
      Widget nextPage;
      if (session == null) {
        nextPage = const WelcomeScreen();
      } else if (hasProfile) {
        nextPage = const MainScaffold();
      } else {
        nextPage = const OnboardingQuestionnaire();
      }

      if (mounted) {
        Navigator.of(context).pushReplacement(
          CircularRevealRoute(
            page: nextPage,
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
