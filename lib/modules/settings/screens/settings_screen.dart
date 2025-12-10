import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../data/models/settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Settings",
          style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Settings>('settings').listenable(),
        builder: (context, Box<Settings> box, _) {
          final settings = box.get('current') ?? Settings();

          return ListView(
            children: [
              SwitchListTile(
                title: Text("Roast Mode", style: GoogleFonts.inter()),
                subtitle: Text(
                  "Turn off if your feelings are hurt easily.",
                  style: GoogleFonts.inter(color: Colors.grey),
                ),
                value: settings.personalityMode == 'roast',
                onChanged: (value) {
                  box.put(
                    'current',
                    Settings(
                      personalityMode: value ? 'roast' : 'wholesome',
                      showHiddenRoast: settings.showHiddenRoast,
                      languageCode: settings.languageCode,
                    ),
                  );
                },
              ),
              SwitchListTile(
                title: Text("Hidden Roast", style: GoogleFonts.inter()),
                subtitle: Text(
                  "Show the tiny superscript roast.",
                  style: GoogleFonts.inter(color: Colors.grey),
                ),
                value: settings.showHiddenRoast,
                onChanged: (value) {
                  box.put(
                    'current',
                    Settings(
                      personalityMode: settings.personalityMode,
                      showHiddenRoast: value,
                      languageCode: settings.languageCode,
                    ),
                  );
                },
              ),
              ListTile(
                title: Text("Language", style: GoogleFonts.inter()),
                subtitle: Text(settings.languageCode, style: GoogleFonts.inter(color: Colors.grey)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  // TODO: Implement language selection
                },
              ),
              const Divider(),
              ListTile(
                title: Text(
                  "Delete All Data",
                  style: GoogleFonts.inter(color: Colors.red),
                ),
                onTap: () async {
                  // Show confirmation dialog
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text("Are you sure?"),
                      content: const Text("This will delete all your habits and progress."),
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
                    // Restart app or exit
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
