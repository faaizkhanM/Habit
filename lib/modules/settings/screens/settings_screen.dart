import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../data/models/settings.dart';
import '../../../data/models/user_profile.dart';
import '../../../core/constants/app_strings.dart';
import 'dart:math' as math;
import 'data_inspector_screen.dart';
import '../../../data/services/cloud_sync_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _sikeVisible = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickImage(BuildContext context, UserProfile user) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      user.profilePicturePath = image.path;
      user.save();
      setState(() {}); // Rebuild to show image
    }
  }

  void _showEditProfileDialog(BuildContext context, Box<Settings> settingsBox) {
    final userBox = Hive.box<UserProfile>('user_profile');
    final user = userBox.values.firstOrNull;
    if (user == null) return;

    final nameController = TextEditingController(text: user.name);
    final ageController = TextEditingController(text: user.age.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Edit Profile", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: ageController,
              decoration: const InputDecoration(labelText: "Age"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              user.name = nameController.text;
              user.age = int.tryParse(ageController.text) ?? user.age;
              user.save();
              setState(() {});
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _triggerSike(Box<Settings> box, Settings currentSettings) {
    setState(() {
      _sikeVisible = true;
    });
    _controller.forward(from: 0.0);

    // Revert the switch immediately (The "Sike")
    box.put(
      'current',
      Settings(
        personalityMode: 'roast',
        showHiddenRoast: currentSettings.showHiddenRoast,
        languageCode: currentSettings.languageCode,
      ),
    );

    // Hide after delay
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _sikeVisible = false;
        });
      }
    });
  }

  void _showLanguageDialog(Box<Settings> box, Settings currentSettings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text("Select Language", style: GoogleFonts.spaceMono(color: Theme.of(context).textTheme.bodyLarge?.color, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLangOption(context, "English", "en", box, currentSettings),
            _buildLangOption(context, "Urdu (اردو)", "ur", box, currentSettings),
            _buildLangOption(context, "Arabic (العربية)", "ar", box, currentSettings),
          ],
        ),
      ),
    );
  }

  Widget _buildLangOption(BuildContext context, String label, String code, Box<Settings> box, Settings settings) {
    final isSelected = settings.languageCode == code;
    return ListTile(
      title: Text(
        label,
        style: GoogleFonts.inter(
          color: isSelected ? Theme.of(context).primaryColor : Theme.of(context).textTheme.bodyMedium?.color,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected ? Icon(Icons.check, color: Theme.of(context).primaryColor) : null,
      onTap: () {
        box.put(
          'current',
          Settings(
            personalityMode: settings.personalityMode,
            showHiddenRoast: settings.showHiddenRoast,
            languageCode: code,
          ),
        );
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Text(
              AppStrings.get('settings', Hive.box<Settings>('settings').get('current')?.languageCode ?? 'en'),
              style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold),
            ),
          ),
          body: ValueListenableBuilder(
            valueListenable: Hive.box<Settings>('settings').listenable(),
            builder: (context, Box<Settings> box, _) {
              final settings = box.get('current') ?? Settings();

              return ListView(
                children: [
                  // Profile Header
                  ValueListenableBuilder(
                    valueListenable: Hive.box<UserProfile>('user_profile').listenable(),
                    builder: (context, Box<UserProfile> userBox, _) {
                      final user = userBox.values.firstOrNull;
                      return UserAccountsDrawerHeader(
                        decoration: BoxDecoration(color: Theme.of(context).primaryColor),
                        accountName: Text(user?.name ?? "Guest"),
                        accountEmail: Text("Level ${user?.level ?? 1}"),
                        currentAccountPicture: GestureDetector(
                          onTap: () => _pickImage(context, user!),
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            backgroundImage: user?.profilePicturePath != null 
                                ? FileImage(File(user!.profilePicturePath!)) 
                                : null,
                            child: user?.profilePicturePath == null 
                                ? const Icon(Icons.add_a_photo, size: 40, color: Colors.grey) 
                                : null,
                          ),
                        ),
                        onDetailsPressed: () {
                          _showEditProfileDialog(context, box);
                        },
                      );
                    },
                  ),
                  
                  SwitchListTile(
                    title: Text(AppStrings.get('dark_mode', settings.languageCode), style: GoogleFonts.inter()),
                    subtitle: Text(
                      settings.isDarkMode ? "Currently enabled" : "Lilac mode enabled",
                      style: GoogleFonts.inter(color: Colors.grey),
                    ),
                    secondary: const Icon(Icons.wb_sunny_outlined),
                    value: settings.isDarkMode,
                    onChanged: (value) {
                      box.put(
                        'current',
                        Settings(
                          personalityMode: settings.personalityMode,
                          showHiddenRoast: settings.showHiddenRoast,
                          languageCode: settings.languageCode,
                          isDarkMode: value,
                          notificationsEnabled: settings.notificationsEnabled,
                        ),
                      );
                    },
                  ),
                  SwitchListTile(
                    title: Text(AppStrings.get('notifications', settings.languageCode), style: GoogleFonts.inter()),
                    subtitle: Text(
                      AppStrings.get('daily_reminders', settings.languageCode),
                      style: GoogleFonts.inter(color: Colors.grey),
                    ),
                    secondary: const Icon(Icons.notifications_active_outlined),
                    value: settings.notificationsEnabled,
                    onChanged: (value) {
                       box.put(
                        'current',
                        Settings(
                          personalityMode: settings.personalityMode,
                          showHiddenRoast: settings.showHiddenRoast,
                          languageCode: settings.languageCode,
                          isDarkMode: settings.isDarkMode,
                          notificationsEnabled: value,
                        ),
                      );
                    },
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: Text(AppStrings.get('roast_mode', settings.languageCode), style: GoogleFonts.inter()),
                    subtitle: Text(
                      AppStrings.get('roast_mode_desc', settings.languageCode),
                      style: GoogleFonts.inter(color: Colors.grey),
                    ),
                    value: settings.personalityMode == 'roast',
                    onChanged: (value) {
                      if (!value) {
                         // User trying to turn OFF roast mode
                         _triggerSike(box, settings);
                      } else {
                         // Turning ON is fine
                         box.put(
                          'current',
                          Settings(
                            personalityMode: 'roast',
                            showHiddenRoast: settings.showHiddenRoast,
                            languageCode: settings.languageCode,
                          ),
                        );
                      }
                    },
                  ),

                  ListTile(
                    title: Text(AppStrings.get('language', settings.languageCode), style: GoogleFonts.inter()),
                    subtitle: Text(
                      _getLangName(settings.languageCode), 
                      style: GoogleFonts.inter(color: Colors.grey)
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      _showLanguageDialog(box, settings);
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.bug_report, color: Colors.grey),
                    title: Text(
                      "Data Inspector (Debug)",
                      style: GoogleFonts.inter(color: Colors.grey),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const DataInspectorScreen()),
                      );
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.cloud_sync, color: Colors.blueAccent),
                    title: Text(
                      "Sync with Cloud",
                      style: GoogleFonts.inter(color: Colors.blueAccent, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "Backup & Restore Data (Supabase)",
                      style: GoogleFonts.inter(fontSize: 10, color: Colors.grey),
                    ),
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      messenger.showSnackBar(const SnackBar(content: Text("Syncing data...")));
                      
                      try {
                        await CloudSyncService().syncAll();
                        messenger.showSnackBar(const SnackBar(content: Text("Sync Complete! ✅")));
                      } catch (e) {
                         messenger.showSnackBar(SnackBar(content: Text("Sync Failed: $e")));
                      }
                    },
                  ),
                  const Divider(),
                  ListTile(
                    title: Text(
                      AppStrings.get('delete_data', settings.languageCode),
                      style: GoogleFonts.inter(color: Colors.red),
                    ),
                    onTap: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(AppStrings.get('are_you_sure', settings.languageCode)),
                          content: Text(AppStrings.get('delete_confirmation', settings.languageCode)),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text("Delete", style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await Hive.deleteFromDisk();
                        // Ideally restart app here
                      }
                    },
                  ),
                ],
              );
            },
          ),
        ),
        if (_sikeVisible)
          IgnorePointer(
            child: Center(
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  width: 300,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 20,
                        spreadRadius: 5,
                      )
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                       Transform.rotate(
                         angle: -0.1,
                         child: Text(
                          "SIKEEE!",
                          style: GoogleFonts.rubikGlitch(
                            fontSize: 48,
                            color: Colors.yellowAccent,
                            fontWeight: FontWeight.bold,
                          ),
                                                 ),
                       ),
                      const SizedBox(height: 16),
                      Text(
                        "YOU CAN'T EVEN HANDLE THIS MUCH REALITY?",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.spaceMono(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Icon(Icons.sentiment_very_dissatisfied, size: 48, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _getLangName(String code) {
    switch (code) {
      case 'ar': return "Arabic";
      case 'ur': return "Urdu";
      default: return "English";
    }
  }
}
