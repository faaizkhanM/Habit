import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import '../../../data/models/user_profile.dart';
import '../../../data/models/habit.dart';
import '../../../data/models/habit_log.dart';
import '../../../data/models/settings.dart';

class DataInspectorScreen extends StatelessWidget {
  const DataInspectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Data Inspector", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
      ),
      body: DefaultTabController(
        length: 4,
        child: Column(
          children: [
            const TabBar(
              isScrollable: true,
              labelColor: Colors.black,
              tabs: [
                Tab(text: "Profile"),
                Tab(text: "Habits"),
                Tab(text: "Logs"),
                Tab(text: "Settings"),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                   _buildBoxView('user_profile'),
                   _buildBoxView('habits'),
                   _buildBoxView('habit_logs'),
                   _buildBoxView('settings'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoxView(String boxName) {
    // We must strongly type the box retrieval to avoid mismatch errors
    if (Hive.isBoxOpen(boxName)) {
      if (boxName == 'user_profile') return _buildList(Hive.box<UserProfile>(boxName));
      if (boxName == 'habits') return _buildList(Hive.box<Habit>(boxName));
      if (boxName == 'habit_logs') return _buildList(Hive.box<HabitLog>(boxName));
      if (boxName == 'settings') return _buildList(Hive.box<Settings>(boxName));
      return _buildList(Hive.box(boxName)); // Fallback
    }

    return FutureBuilder(
      future: Hive.openBox(boxName),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
           return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }

        // After opening, same type logic applies
        if (boxName == 'user_profile') return _buildList(Hive.box<UserProfile>(boxName));
        if (boxName == 'habits') return _buildList(Hive.box<Habit>(boxName));
        if (boxName == 'habit_logs') return _buildList(Hive.box<HabitLog>(boxName));
        if (boxName == 'settings') return _buildList(Hive.box<Settings>(boxName));
        return _buildList(Hive.box(boxName));
      },
    );
  }

  Widget _buildList(Box box) {
    if (box.isEmpty) {
      return const Center(child: Text("Box is empty"));
    }

    final keys = box.keys.toList();
    
    return ListView.builder(
      itemCount: keys.length,
      itemBuilder: (context, index) {
        final key = keys[index];
        final value = box.get(key);
        
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ExpansionTile(
            title: Text("$key", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
            subtitle: Text(value.runtimeType.toString(), style: GoogleFonts.inter(fontSize: 10, color: Colors.grey)),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: const Color(0xFF1E1E1E), // Terminal Dark
                child: SelectableText(
                  _prettyPrint(value),
                  style: GoogleFonts.sourceCodePro(
                    fontSize: 12,
                    color: const Color(0xFF00FF41), // Hacker Green
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _prettyPrint(dynamic value) {
    try {
      if (value == null) return "null";

      // 1. Handle Specific Models
      if (value is Settings) {
        return "Settings {\n"
            "  darkMode: ${value.isDarkMode},\n"
            "  notifications: ${value.notificationsEnabled},\n"
            "  language: ${value.languageCode},\n"
            "  personality: ${value.personalityMode}\n"
            "}";
      }
      if (value is UserProfile) {
        return "Profile {\n"
            "  name: ${value.name},\n"
            "  level: ${value.level},\n"
            "  hp: ${value.hp}/${value.maxHp},\n"
            "  xp: ${value.xp},\n"
            "  gold: ${value.gold}\n"
            "}";
      }
      if (value is Habit) {
        return "Habit {\n"
            "  title: ${value.title},\n"
            "  streak: ${value.streak},\n"
            "  active: ${value.isActive}\n"
            "}";
      }
      if (value is HabitLog) {
        return "Log {\n"
            "  date: ${value.date.toIso8601String().substring(0, 10)},\n"
            "  completed: ${value.isCompleted}\n"
            "}";
      }

      // 2. Primitives
      if (value is String || value is num || value is bool) {
        return value.toString();
      }
      
      // 3. Collections
      if (value is List) {
        return "List[${value.length}]:\n${value.map((e) => _prettyPrint(e)).join('\n---\n')}";
      }

      // 4. Fallback
      return value.toString();
    } catch (e) {
      return "Error parsing: $e";
    }
  }
}
