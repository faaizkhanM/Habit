import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:confetti/confetti.dart';
import '../../data/models/user_profile.dart';
import '../../data/providers/global_effects_provider.dart';
import 'package:provider/provider.dart';

class GlobalEffectsWrapper extends StatefulWidget {
  final Widget child;
  const GlobalEffectsWrapper({super.key, required this.child});

  @override
  State<GlobalEffectsWrapper> createState() => _GlobalEffectsWrapperState();
}

class _GlobalEffectsWrapperState extends State<GlobalEffectsWrapper> {
  late ConfettiController _confettiController;
  Timer? _glitchTimer;
  double _xOffset = 0;
  double _yOffset = 0;
  double _opacity = 1.0;
  Color? _colorFilter;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _startGlitchLoop();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _glitchTimer?.cancel();
    super.dispose();
  }

  void _startGlitchLoop() {
    // Check HP every second? Or just reactive.
    // The visual glitch update needs to be fast (e.g. 50ms) IF active.
    _glitchTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (mounted) {
        final box = Hive.box<UserProfile>('user_profile');
        final user = box.values.firstOrNull;
        
        if (user != null && (user.hp / user.maxHp) < 0.3) {
           // Low HP: Glitch Mode
           final random = Random();
           if (random.nextDouble() > 0.7) {
             setState(() {
               _xOffset = (random.nextDouble() - 0.5) * 10; // +/- 5px
               _yOffset = (random.nextDouble() - 0.5) * 4;
               _opacity = 0.9 + (random.nextDouble() * 0.1);
               _colorFilter = random.nextBool() ? Colors.red.withValues(alpha: 0.1) : Colors.cyan.withValues(alpha: 0.1);
             });
           } else {
             _resetGlitch();
           }
        } else {
           _resetGlitch();
        }
      }
    });
  }

  void _resetGlitch() {
    if (_xOffset != 0 || _yOffset != 0) {
      setState(() {
        _xOffset = 0;
        _yOffset = 0;
        _opacity = 1.0;
        _colorFilter = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to global effects
    final effectsProvider = Provider.of<GlobalEffectsProvider>(context);
    if (effectsProvider.shouldPlayConfetti) {
       _confettiController.play();
    }

    return ValueListenableBuilder(
      valueListenable: Hive.box<UserProfile>('user_profile').listenable(),
      builder: (context, Box<UserProfile> box, _) {
        final user = box.values.firstOrNull;
        final isLowHp = user != null && (user.hp / user.maxHp) < 0.3;

        return Stack(
          children: [
            // Main Content with Glitch Transform
            Transform.translate(
              offset: Offset(_xOffset, _yOffset),
               child: Container(
                 foregroundDecoration: _colorFilter != null ? BoxDecoration(
                   color: _colorFilter,
                   backgroundBlendMode: BlendMode.srcOver // distinct color tint
                 ) : null,
                 child: widget.child
               ),
            ),
            
            // Critical Overlay
            if (isLowHp)
               IgnorePointer(
                 child: Container(
                   decoration: BoxDecoration(
                     border: Border.all(color: Colors.red.withValues(alpha: 0.15), width: 2),
                     gradient: LinearGradient(
                       begin: Alignment.topCenter,
                       end: Alignment.bottomCenter,
                       colors: [
                         Colors.red.withValues(alpha: 0.05),
                         Colors.transparent,
                         Colors.red.withValues(alpha: 0.05),
                       ]
                     )
                   ),
                 ),
               ),

            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
              ),
            ),
          ],
        );
      },
    );
  }
}
