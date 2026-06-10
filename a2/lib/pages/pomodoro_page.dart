import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_timer/models/timer_state.dart';
import '../providers/timer_notifier.dart';
import '../widgets/circular_timer_progress.dart';
import '../widgets/control_buttons.dart';

class PomodoroPage extends ConsumerWidget {
  const PomodoroPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(timerProvider);
    final backgroundColor = timerState.themeColor.withOpacity(0.1);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      color: backgroundColor,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'Pomodoro Timer',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: timerState.themeColor,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        body: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 1),
              // Timer circulaire avec progression
              Center(
                child: CircularTimerProgress(state: timerState),
              ),
              const Spacer(flex: 1),
              // Boutons de contrôle
              const ControlButtons(),
              const SizedBox(height: 40),
              // Informations supplémentaires
              _buildInfoCard(timerState),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(TimerState state) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildInfoItem(
            icon: Icons.timer,
            label: 'Statut',
            value: _getStatusText(state.status),
            color: state.themeColor,
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.grey.withOpacity(0.3),
          ),
          _buildInfoItem(
            icon: Icons.repeat,
            label: 'Cycle actuel',
            value: state.modeMessage,
            color: state.themeColor,
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.grey.withOpacity(0.3),
          ),
          _buildInfoItem(
            icon: Icons.check_circle,
            label: 'Cycles faits',
            value: '${state.cyclesCompletes}',
            color: state.themeColor,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  String _getStatusText(TimerStatus status) {
    switch (status) {
      case TimerStatus.repos:
        return 'Prêt';
      case TimerStatus.enCours:
        return 'En cours';
      case TimerStatus.enPause:
        return 'En pause';
      case TimerStatus.termine:
        return 'Terminé';
    }
  }
}