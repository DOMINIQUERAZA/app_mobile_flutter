import 'package:flutter/material.dart';
import '../models/entree_journal.dart';

class HumeurSelector extends StatelessWidget {
  final String selectedHumeur;
  final Function(String) onHumeurSelected;

  const HumeurSelector({
    Key? key,
    required this.selectedHumeur,
    required this.onHumeurSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Comment vous sentez-vous ?',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: EntreeJournal.humeursDisponibles.map((humeur) {
            final emoji = EntreeJournal.humeurEmoji[humeur] ?? '📝';
            final couleur = EntreeJournal.humeurCouleur[humeur] ?? Colors.grey;
            final isSelected = selectedHumeur == humeur;
            
            return ChoiceChip(
              label: Text('$emoji $humeur'),
              selected: isSelected,
              onSelected: (_) => onHumeurSelected(humeur),
              backgroundColor: Colors.grey[200],
              selectedColor: couleur.withOpacity(0.3),
              labelStyle: TextStyle(
                color: isSelected ? couleur : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}