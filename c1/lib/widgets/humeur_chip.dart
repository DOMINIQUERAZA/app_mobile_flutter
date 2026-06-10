import 'package:flutter/material.dart';
import '../models/entree_journal.dart';

class HumeurChip extends StatelessWidget {
  final String humeur;
  final bool isSelected;
  final VoidCallback onTap;

  const HumeurChip({
    Key? key,
    required this.humeur,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final emoji = EntreeJournal.humeurEmoji[humeur] ?? '📝';
    final couleur = EntreeJournal.humeurCouleur[humeur] ?? Colors.grey;
    
    return FilterChip(
      label: Text('$emoji $humeur'),
      selected: isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: Colors.grey[200],
      selectedColor: couleur.withOpacity(0.3),
      checkmarkColor: couleur,
      labelStyle: TextStyle(
        color: isSelected ? couleur : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}