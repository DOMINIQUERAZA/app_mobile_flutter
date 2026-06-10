import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';

class EntreeJournal {
  final int? id;
  final String titre;
  final String contenu;
  final String humeur;
  final DateTime dateCreation;
  final DateTime dateModification;
  final List<String> tags;

  const EntreeJournal({
    this.id,
    required this.titre,
    required this.contenu,
    required this.humeur,
    required this.dateCreation,
    required this.dateModification,
    required this.tags,
  });

  // Humeurs disponibles
  static const List<String> humeursDisponibles = [
    'heureux',
    'triste',
    'neutre',
    'stressé',
    'énergique',
  ];

  static const Map<String, String> humeurEmoji = {
    'heureux': '😊',
    'triste': '😢',
    'neutre': '😐',
    'stressé': '😰',
    'énergique': '⚡',
  };

  static const Map<String, Color> humeurCouleur = {
    'heureux': Colors.green,
    'triste': Colors.blue,
    'neutre': Colors.grey,
    'stressé': Colors.orange,
    'énergique': Colors.purple,
  };

  String get humeurEmojiText => humeurEmoji[humeur] ?? '📝';
  Color get humeurColor => humeurCouleur[humeur] ?? Colors.grey;

  // Convertir en Map pour SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titre': titre,
      'contenu': contenu,
      'humeur': humeur,
      'date_creation': dateCreation.millisecondsSinceEpoch,
      'date_modification': dateModification.millisecondsSinceEpoch,
      'tags': json.encode(tags),
    };
  }

  // Créer depuis Map SQLite
  factory EntreeJournal.fromMap(Map<String, dynamic> map) {
    return EntreeJournal(
      id: map['id'],
      titre: map['titre'],
      contenu: map['contenu'],
      humeur: map['humeur'],
      dateCreation: DateTime.fromMillisecondsSinceEpoch(map['date_creation']),
      dateModification: DateTime.fromMillisecondsSinceEpoch(map['date_modification']),
      tags: json.decode(map['tags']).cast<String>(),
    );
  }

  EntreeJournal copyWith({
    int? id,
    String? titre,
    String? contenu,
    String? humeur,
    DateTime? dateCreation,
    DateTime? dateModification,
    List<String>? tags,
  }) {
    return EntreeJournal(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      contenu: contenu ?? this.contenu,
      humeur: humeur ?? this.humeur,
      dateCreation: dateCreation ?? this.dateCreation,
      dateModification: dateModification ?? this.dateModification,
      tags: tags ?? this.tags,
    );
  }

  // Formater la date pour l'affichage
  String get dateFormatee {
    return '${dateCreation.day}/${dateCreation.month}/${dateCreation.year} à ${dateCreation.hour.toString().padLeft(2, '0')}:${dateCreation.minute.toString().padLeft(2, '0')}';
  }

  String get dateCourte {
    return '${dateCreation.day}/${dateCreation.month}/${dateCreation.year}';
  }
}