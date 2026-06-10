import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TimerDisplay extends StatelessWidget {
  final int secondesRestantes;

  const TimerDisplay({
    Key? key,
    required this.secondesRestantes,
  }) : super(key: key);

  String _formatTime() {
    final minutes = secondesRestantes ~/ 60;
    final secondes = secondesRestantes % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secondes.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        return ScaleTransition(scale: animation, child: child);
      },
      child: Text(
        _formatTime(),
        key: ValueKey<int>(secondesRestantes),
        style: const TextStyle(
          fontSize: 64,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
          letterSpacing: 2,
        ),
      ),
    );
  }
}