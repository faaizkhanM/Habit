import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/models/user_profile.dart';
import '../../../../data/services/rpg_service.dart';
import '../../../../data/services/cloud_sync_service.dart';

class RpgHeader extends StatefulWidget {
  const RpgHeader({super.key});

  @override
  State<RpgHeader> createState() => _RpgHeaderState();
}

class _RpgHeaderState extends State<RpgHeader> {
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
       _checkName();
    });
  }

  void _checkName() {
    final box = Hive.box<UserProfile>('user_profile');
    final user = box.values.firstOrNull;
    if (user != null && user.name == "Adventurer") {
      _showNameDialog(context, user);
    }
  }

  void _showNameDialog(BuildContext context, UserProfile user) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1c1c1e),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Who are you again?", style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("I seem to have forgotten your name. Remind me so I can roast you properly.", style: GoogleFonts.inter(color: Colors.white70)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: "Enter your name",
                hintStyle: TextStyle(color: Colors.white30),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF00FF41))),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                 // 1. Update Hive
                 final newProfile = UserProfile(
                   userId: user.userId,
                   name: controller.text.trim(),
                   age: user.age,
                   sleepHours: user.sleepHours,
                   weightKg: user.weightKg,
                   heightCm: user.heightCm,
                   allergies: user.allergies,
                   weakPoints: user.weakPoints,
                   languageCode: user.languageCode,
                   createdAt: user.createdAt,
                   hp: user.hp,
                   maxHp: user.maxHp,
                   xp: user.xp,
                   level: user.level,
                   gold: user.gold,
                   classType: user.classType,
                 );
                 await Hive.box<UserProfile>('user_profile').put(user.key, newProfile);
                 
                 // 2. Sync to Cloud
                 await CloudSyncService().uploadProfile();
                 
                 if(mounted) Navigator.pop(context);
              }
            },
            child: const Text("Confirm Identity", style: TextStyle(color: Color(0xFF00FF41), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<UserProfile>('user_profile').listenable(),
      builder: (context, Box<UserProfile> box, _) {
        final user = box.values.firstOrNull;
        if (user == null) return const SizedBox.shrink();

        final maxXp = RpgService.calculateMaxXp(user.level);
        final hpPercent = (user.hp / user.maxHp).clamp(0.0, 1.0);
        final xpPercent = (user.xp / maxXp).clamp(0.0, 1.0);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              Row(
                children: [
                   // Avatar
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        "Lv.${user.level}",
                        style: GoogleFonts.spaceMono(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onDoubleTap: () => _showNameDialog(context, user),
                              child: Text(
                                user.name.toUpperCase(),
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(Icons.monetization_on, color: Colors.amber, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  user.gold.toStringAsFixed(1),
                                  style: GoogleFonts.spaceMono(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Warrior • ${RpgService.getLevelTitle(user.level)}",
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Bars
              _buildBar(context, "HP", hpPercent, Colors.redAccent, "${user.hp.toInt()}/${user.maxHp.toInt()}"),
              const SizedBox(height: 8),
              _buildBar(context, "XP", xpPercent, Colors.amber, "${user.xp.toInt()}/${maxXp.toInt()}"),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBar(BuildContext context, String label, double percent, Color color, String text) {
    return Row(
      children: [
        SizedBox(
          width: 24,
          child: Text(
            label,
            style: GoogleFonts.spaceMono(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SizedBox(
            height: 14,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percent,
                    backgroundColor: color.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 14,
                  ),
                ),
                Center(
                  child: Text(
                    text,
                    style: GoogleFonts.spaceMono(
                      fontSize: 9,
                      color: Colors.white.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w600,
                      shadows: [
                        Shadow(color: Colors.black.withOpacity(0.5), offset: Offset(0, 1), blurRadius: 2)
                      ]
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
