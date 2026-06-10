import 'dart:ui';

import 'package:flutter/material.dart';

enum TimerStatus {
  repos,     // Initial, non démarré
  enCours,   // En cours de décompte
  enPause,   // En pause
  termine,   // Terminé (cycle terminé en attente d'action)
}

class TimerState {
  final int secondesRestantes;
  final TimerStatus status;
  final int cyclesCompletes;
  final bool estPause; // true = pause, false = travail

  const TimerState({
    required this.secondesRestantes,
    required this.status,
    required this.cyclesCompletes,
    required this.estPause,
  });

  // Durée d'un cycle de travail (25 min = 1500 secondes)
  static const int dureeTravail = 25 * 60;
  
  // Durée d'une pause (5 min = 300 secondes)
  static const int dureePause = 5 * 60;

  // État initial
  factory TimerState.initial() {
    return const TimerState(
      secondesRestantes: dureeTravail,
      status: TimerStatus.repos,
      cyclesCompletes: 0,
      estPause: false,
    );
  }

  // Getter pour le temps formaté MM:SS
  String get tempsFormate {
    final minutes = secondesRestantes ~/ 60;
    final secondes = secondesRestantes % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secondes.toString().padLeft(2, '0')}';
  }

  // Progression (0.0 à 1.0) pour la barre circulaire
  double get progression {
    final dureeMax = estPause ? dureePause : dureeTravail;
    return 1.0 - (secondesRestantes / dureeMax);
  }

  // Couleur de l'interface selon le mode
  Color get themeColor {
    if (estPause) {
      return Colors.green;
    }
    return Colors.red;
  }

  // Message du mode actuel
  String get modeMessage {
    if (estPause) {
      return 'Pause';
    }
    return 'Travail';
  }

  TimerState copyWith({
    int? secondesRestantes,
    TimerStatus? status,
    int? cyclesCompletes,
    bool? estPause,
  }) {
    return TimerState(
      secondesRestantes: secondesRestantes ?? this.secondesRestantes,
      status: status ?? this.status,
      cyclesCompletes: cyclesCompletes ?? this.cyclesCompletes,
      estPause: estPause ?? this.estPause,
    );
  }
}