import 'package:flutter/material.dart';
import '../models/prevision_data.dart';

class PrevisionCard extends StatelessWidget {
  final PrevisionData prevision;

  const PrevisionCard({Key? key, required this.prevision}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              prevision.getJour(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              prevision.getHeure(),
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Image.network(
              prevision.getIconUrl(),
              width: 40,
              height: 40,
            ),
            const SizedBox(height: 8),
            Text(
              prevision.getTemperatureFormatee(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              prevision.description,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}