import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:projectapp/data/models/user_profile.dart';
import 'package:projectapp/modules/dashboard/screens/main_scaffold.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:projectapp/data/services/cloud_sync_service.dart';

class OnboardingQuestionnaire extends StatefulWidget {
  const OnboardingQuestionnaire({super.key});

  @override
  State<OnboardingQuestionnaire> createState() => _OnboardingQuestionnaireState();
}

class _OnboardingQuestionnaireState extends State<OnboardingQuestionnaire> {
  final PageController _pageController = PageController();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _sleepController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _weakPointsController = TextEditingController();
  
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
  }

  void _nextPage() {
    if (_currentPage < 6) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  bool _isSaving = false;

  Future<void> _finishOnboarding() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final box = await Hive.openBox<UserProfile>('user_profile');
      final currentUser = Supabase.instance.client.auth.currentUser;

      if (currentUser == null) {
        throw Exception("No authenticated user found. Please log in again.");
      }
      
      final profile = UserProfile(
        name: _nameController.text.isEmpty ? "Adventurer" : _nameController.text,
        age: int.tryParse(_ageController.text) ?? 25,
        sleepHours: double.tryParse(_sleepController.text) ?? 7.0,
        weightKg: double.tryParse(_weightController.text) ?? 70.0,
        heightCm: double.tryParse(_heightController.text) ?? 170.0,
        allergies: _allergiesController.text.split(',').map((e) => e.trim()).toList(),
        weakPoints: _weakPointsController.text.split(',').map((e) => e.trim()).toList(),
        languageCode: 'en',
        createdAt: DateTime.now(),
        userId: currentUser.id,
        classType: 'Explorer',
      );

      await box.put(profile.userId, profile); // UseuserId as key for easier lookup
      
      // Sync to Cloud
      try {
        await CloudSyncService().uploadProfile();
      } catch (e) {
        print("Cloud sync failed (non-fatal): $e");
      }

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MainScaffold()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error saving profile: $e"),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: [
                  _buildQuestionPage(
                    "What's your name?",
                    "I need to know who I'm roasting.",
                    _nameController,
                    TextInputType.name,
                  ),
                  _buildQuestionPage(
                    "How old are you?",
                    "Don't lie.",
                    _ageController,
                    TextInputType.number,
                  ),
                  _buildQuestionPage(
                    "Hours of sleep?",
                    "Be honest. 3 hours doesn't count as sleep.",
                    _sleepController,
                    TextInputType.number,
                  ),
                  _buildQuestionPage(
                    "Weight (kg)?",
                    "Just for science.",
                    _weightController,
                    TextInputType.number,
                  ),
                  _buildQuestionPage(
                    "Height (cm)?",
                    "Are you short? It's okay.",
                    _heightController,
                    TextInputType.number,
                  ),
                  _buildQuestionPage(
                    "Allergies?",
                    "Comma separated. Don't die on me.",
                    _allergiesController,
                    TextInputType.text,
                  ),
                  _buildQuestionPage(
                    "Weak points?",
                    "Back pain? Knee pain? Existential dread?",
                    _weakPointsController,
                    TextInputType.text,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _nextPage,
                  child: _isSaving 
                    ? const SizedBox(
                        height: 24, 
                        width: 24, 
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                      )
                    : Text(_currentPage == 6 ? "Finish" : "Next"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionPage(
    String question,
    String subtitle,
    TextEditingController controller,
    TextInputType inputType,
  ) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: GoogleFonts.spaceMono(
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 16,
              color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: controller,
            keyboardType: inputType,
            style: GoogleFonts.inter(fontSize: 24),
            decoration: const InputDecoration(
              border: UnderlineInputBorder(),
              enabledBorder: UnderlineInputBorder(),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.teal, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
