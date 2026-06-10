import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/timer_notifier.dart';
import '../models/timer_state.dart';

class ControlButtons extends ConsumerWidget {
  const ControlButtons({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(timerProvider);
    final timerNotifier = ref.read(timerProvider.notifier);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Bouton Démarrer (visible uniquement quand l'appareil est en repos ou termine)
        if (timerState.status == TimerStatus.repos ||
            timerState.status == TimerStatus.termine)
          _buildButton(
            icon: Icons.play_arrow,
            label: 'Démarrer',
            color: Colors.green,
            onPressed: () => timerNotifier.demarrer(),
          ),

        // Bouton Pause (visible quand en cours)
        if (timerState.status == TimerStatus.enCours)
          _buildButton(
            icon: Icons.pause,
            label: 'Pause',
            color: Colors.orange,
            onPressed: () => timerNotifier.mettreEnPause(),
          ),

        // Bouton Reprendre (visible quand en pause)
        if (timerState.status == TimerStatus.enPause)
          _buildButton(
            icon: Icons.play_arrow,
            label: 'Reprendre',
            color: Colors.blue,
            onPressed: () => timerNotifier.reprendre(),
          ),

        const SizedBox(width: 16),

        // Bouton Réinitialiser (toujours visible)
        _buildButton(
          icon: Icons.refresh,
          label: 'Réinitialiser',
          color: Colors.red,
          onPressed: () => timerNotifier.reinitialiser(),
        ),
      ],
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        elevation: 2,
      ),
    );
  }
}