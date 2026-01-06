import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class LotusLoader extends StatelessWidget {
  final double width;
  final double height;
  final bool isLooping;

  const LotusLoader({
    super.key,
    this.width = 150,
    this.height = 150,
    this.isLooping = true,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Lottie.asset(
        'assets/animations/Lotus.json',
        width: width,
        height: height,
        fit: BoxFit.contain,
        repeat: isLooping,
        errorBuilder: (context, error, stackTrace) {
          // Fallback if asset missing or error
          return const SizedBox(
            width: 50,
            height: 50,
            child: CircularProgressIndicator(),
          );
        },
      ),
    );
  }
}
