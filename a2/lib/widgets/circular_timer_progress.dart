import 'package:flutter/material.dart';
import 'package:pomodoro_timer/widgets/timer_display.dart';
import '../models/timer_state.dart';

class CircularTimerProgress extends StatelessWidget {
  final TimerState state;

  const CircularTimerProgress({
    Key? key,
    required this.state,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Cercle de fond (gris clair)
          CircularProgressIndicator(
            value: 1.0,
            strokeWidth: 12,
            backgroundColor: Colors.grey.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.transparent),
          ),
          // Cercle de progression
          TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: state.progression),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            builder: (context, double value, child) {
              return CircularProgressIndicator(
                value: value,
                strokeWidth: 12,
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation<Color>(state.themeColor),
              );
            },
          ),
          // Contenu central
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Affichage du temps
                TimerDisplay(secondesRestantes: state.secondesRestantes),
                const SizedBox(height: 16),
                // Indicateur du mode actuel
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: state.themeColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    state.modeMessage,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: state.themeColor,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Cycles complétés
                Text(
                  'Cycles complétés: ${state.cyclesCompletes}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}