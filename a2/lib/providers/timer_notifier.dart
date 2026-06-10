import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:riverpod/riverpod.dart';
import 'package:vibration/vibration.dart';
import '../models/timer_state.dart';

class TimerNotifier extends StateNotifier<TimerState> {
  Timer? _timer;

  TimerNotifier() : super(TimerState.initial());

  // Démarrer le minuteur
  void demarrer() {
    // Annuler tout timer existant
    _timer?.cancel();

    // Si l'état est termine, réinitialiser le cycle actuel
    if (state.status == TimerStatus.termine) {
      if (state.estPause) {
        // Recommencer une pause
        state = state.copyWith(
          secondesRestantes: TimerState.dureePause,
          status: TimerStatus.enCours,
        );
      } else {
        // Recommencer un cycle de travail
        state = state.copyWith(
          secondesRestantes: TimerState.dureeTravail,
          status: TimerStatus.enCours,
        );
      }
    } else {
      state = state.copyWith(status: TimerStatus.enCours);
    }

    _startTimer();
  }

  // Lancer le timer périodique
  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.status != TimerStatus.enCours) return;

      if (state.secondesRestantes > 0) {
        // Décrémenter le temps
        state = state.copyWith(
          secondesRestantes: state.secondesRestantes - 1,
        );
      } else {
        // Temps écoulé, passer au cycle suivant
        _passerAuCycleSuivant();
      }
    });
  }

  // Passer au cycle suivant (travail -> pause ou pause -> travail)
  void _passerAuCycleSuivant() {
    // Annuler le timer actuel
    _timer?.cancel();
    _timer = null;

    // Jouer la vibration
    _vibrer();

    if (!state.estPause) {
      // Fin d'un cycle de travail -> passage en pause
      final nouveauxCycles = state.cyclesCompletes + 1;
      
      state = state.copyWith(
        secondesRestantes: TimerState.dureePause,
        status: TimerStatus.termine,
        cyclesCompletes: nouveauxCycles,
        estPause: true,
      );
    } else {
      // Fin d'une pause -> retour au travail
      state = state.copyWith(
        secondesRestantes: TimerState.dureeTravail,
        status: TimerStatus.termine,
        estPause: false,
      );
    }
  }

  // Vibrer à la fin d'un cycle
  Future<void> _vibrer() async {
    try {
      final hasVibrator = await Vibration.hasVibrator();
      final hasAmplitude = await Vibration.hasAmplitudeControl();
      
      if (hasVibrator == true) {
        if (hasAmplitude == true) {
          // Vibration avec pattern et amplitude
          await Vibration.vibrate(pattern: [500, 500, 500], intensities: [128, 128, 128]);
        } else {
          // Vibration simple
          await Vibration.vibrate(duration: 500);
        }
      }
    } catch (e) {
      debugPrint('Vibration non disponible: $e');
    }
  }

  // Mettre en pause
  void mettreEnPause() {
    if (state.status == TimerStatus.enCours) {
      _timer?.cancel();
      _timer = null;
      state = state.copyWith(status: TimerStatus.enPause);
    }
  }

  // Reprendre le décompte
  void reprendre() {
    if (state.status == TimerStatus.enPause) {
      state = state.copyWith(status: TimerStatus.enCours);
      _startTimer();
    }
  }

  // Réinitialiser complètement
  void reinitialiser() {
    _timer?.cancel();
    _timer = null;
    state = TimerState.initial();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

// Provider à utiliser dans l'application
final timerProvider = StateNotifierProvider<TimerNotifier, TimerState>((ref) {
  return TimerNotifier();
});