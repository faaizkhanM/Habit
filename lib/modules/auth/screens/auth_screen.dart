import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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
      _showSnack("Please enter both email and password.");
      setState(() => _isLoading = false);
      return;
    }

    try {
      if (_isLogin) {
        await _authService.signIn(email: email, password: password);
        if (!mounted) return;
        
        // Check if user has profile data
        final userBox = await Hive.openBox<UserProfile>('user_profile');
        final userId = _authService.currentUser?.id;
        final hasProfile = userBox.values.any((p) => p.userId == userId);

        if (hasProfile) {
           Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const MainScaffold()),
            (route) => false,
          );
        } else {
           // Create default profile
           final defaultProfile = UserProfile(
             userId: userId!,
             name: "New Athlete",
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
           
           Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const MainScaffold()),
            (route) => false,
          );
        }
      } else {
        await _authService.signUp(email: email, password: password);
        if (!mounted) return;
        
        // Show verification dialog
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text("Check your Inbox"),
            content: Text("We've sent a verification link to $email.\nPlease verify your email to continue."),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  // Optionally switch to login mode here or prevent navigation until verified
                  setState(() => _isLogin = true);
                }, 
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      final message = e is AuthException ? e.message : "An unexpected error occurred.";
      _showSnack(message, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showSnack("Please enter your email address first.");
      return;
    }

    try {
      await _authService.resetPasswordForEmail(email);
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Reset Email Sent"),
          content: Text("Check $email for the password reset link."),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );
    } catch (e) {
      final message = e is AuthException ? e.message : "Failed to send reset email.";
      _showSnack(message, isError: true);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent.shade200 : Colors.black87,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450), // Mobile readable width
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Minimal Header
                    Text(
                      _isLogin ? "Welcome\nBack" : "Create\nAccount",
                      style: GoogleFonts.outfit(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.start,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _isLogin 
                          ? "Enter your details to continue." 
                          : "Join us and start your journey today.",
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Clean Form
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: "Email",
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Password",
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                    ),
                    
                    if (_isLogin) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _resetPassword,
                          child: Text(
                            "Forgot Password?",
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                    
                    const SizedBox(height: 32),
                    
                    ElevatedButton(
                      onPressed: _isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        elevation: 0,
                      ),
                      child: _isLoading 
                        ? const SizedBox(
                            width: 24, 
                            height: 24, 
                            child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white)
                          )
                        : Text(
                            _isLogin ? "Log In" : "Sign Up",
                            style: const TextStyle(fontSize: 18),
                        ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    Center(
                      child: TextButton(
                        onPressed: () => setState(() => _isLogin = !_isLogin),
                        child: RichText(
                          text: TextSpan(
                            text: _isLogin ? "New user? " : "Has account? ", // Shortened for clean look
                            style: GoogleFonts.outfit(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)
                            ),
                            children: [
                              TextSpan(
                                text: _isLogin ? "Register" : "Log In",
                                style: GoogleFonts.outfit(
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
