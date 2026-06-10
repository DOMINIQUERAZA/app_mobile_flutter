import 'package:flutter/material.dart';

class ProgressionIndicator extends StatelessWidget {
  final int etapeActuelle;

  const ProgressionIndicator({
    Key? key,
    required this.etapeActuelle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progression = etapeActuelle / 3;

    return Column(
      children: [
        LinearProgressIndicator(
          value: progression,
          backgroundColor: Colors.grey[200],
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildEtapeIndicateur(1, 'Informations\npersonnelles'),
            _buildEtapeIndicateur(2, 'Coordonnées'),
            _buildEtapeIndicateur(3, 'Sécurité'),
          ],
        ),
      ],
    );
  }

  Widget _buildEtapeIndicateur(int numero, String label) {
    final isActive = numero <= etapeActuelle;
    final isCurrent = numero == etapeActuelle;

    return Expanded(
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? Colors.blue : Colors.grey[300],
              border: isCurrent
                  ? Border.all(color: Colors.blue, width: 3)
                  : null,
            ),
            child: Center(
              child: Text(
                '$numero',
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              color: isActive ? Colors.blue : Colors.grey,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}