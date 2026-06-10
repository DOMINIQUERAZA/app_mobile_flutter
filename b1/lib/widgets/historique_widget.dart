import 'package:flutter/material.dart';

class HistoriqueWidget extends StatelessWidget {
  final List<String> historique;
  final Function(String) onVilleSelected;
  final VoidCallback onClear;

  const HistoriqueWidget({
    Key? key,
    required this.historique,
    required this.onVilleSelected,
    required this.onClear,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (historique.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Dernières recherches',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              TextButton(
                onPressed: onClear,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Effacer',
                  style: TextStyle(fontSize: 12, color: Colors.red),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: historique.map((ville) {
              return ActionChip(
                label: Text(ville),
                onPressed: () => onVilleSelected(ville),
                backgroundColor: Colors.blue.withOpacity(0.1),
                avatar: const Icon(Icons.history, size: 16),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}