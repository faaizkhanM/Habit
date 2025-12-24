import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projectapp/modules/onboarding/screens/onboarding_questionnaire.dart';
import 'package:projectapp/modules/dashboard/screens/main_scaffold.dart';
import 'package:projectapp/modules/auth/services/auth_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../data/models/user_profile.dart';

class AuthScreen extends StatefulWidget {
  final bool isLogin;

  const AuthScreen({super.key, this.isLogin = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late bool _isLogin;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isLogin = widget.isLogin;
  }

  Future<void> _submit() async {
    setState(() => _isLoading = true);
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter email and password, genius.")),
      );
      setState(() => _isLoading = false);
      return;
    }

    try {
      if (_isLogin) {
        await _authService.signIn(email: email, password: password);
        if (!mounted) return;
        
        // Check if user has profile data
        // Check if user has profile data
        final userBox = await Hive.openBox<UserProfile>('user_profile');
        final userId = _authService.currentUser?.id;
        final hasProfile = userBox.values.any((p) => p.userId == userId);

        if (hasProfile) {
           Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainScaffold()),
          );
        } else {
           // Logged in but missing profile? create default one to skip onboarding
           final defaultProfile = UserProfile(
             userId: userId!,
             name: "Adventurer", // Default name
             age: 25,
             sleepHours: 7,
             weightKg: 70,
             heightCm: 175,
             allergies: [],
             weakPoints: [],
             languageCode: 'en',
             createdAt: DateTime.now(),
             classType: 'Explorer',
           );
           
           await userBox.add(defaultProfile);
           
           Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainScaffold()),
          );
        }
      } else {
        await _authService.signUp(email: email, password: password);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Account created. Welcome to the struggle.")),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const OnboardingQuestionnaire()),
        );
      }
    } catch (e) {
      if (!mounted) return;
      
      // If login fails, suggest signing up
      if (_isLogin) {
         showDialog(
           context: context,
           builder: (context) => AlertDialog(
             backgroundColor: const Color(0xFF1c1c1e),
             title: Text("Not found?", style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
             content: Text("That account doesn't seem to exist (or you typed it wrong). Want to create it?", style: GoogleFonts.inter(color: Colors.white70)),
             actions: [
               TextButton(
                 onPressed: () => Navigator.pop(context),
                 child: const Text("Try Again", style: TextStyle(color: Colors.grey)),
               ),
               TextButton(
                 onPressed: () {
                   Navigator.pop(context);
                   setState(() {
                     _isLogin = false;
                   });
                 },
                 child: const Text("Sign Up", style: TextStyle(color: Color(0xFF00FF41), fontWeight: FontWeight.bold)),
               ),
             ],
           ),
         );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${e.toString().split('Exception: ').last}")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isLogin ? "Back again?" : "Let's pretend.",
                style: GoogleFonts.spaceMono(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isLogin 
                    ? "Proud of you... kind of." 
                    : "Let's pretend you have your life together. Sign up?",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 48),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: "Email",
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(_isLogin ? "Log In" : "Sign Up"),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      _isLogin = !_isLogin;
                    });
                  },
                  child: Text(
                    _isLogin ? "New here? Sign up." : "Already have an account? Log in.",
                    style: GoogleFonts.inter(
                      color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
