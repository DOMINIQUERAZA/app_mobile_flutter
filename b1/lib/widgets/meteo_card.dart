import 'package:flutter/material.dart';
import '../models/meteo_data.dart';

class MeteoCard extends StatelessWidget {
  final MeteoData meteo;

  const MeteoCard({Key? key, required this.meteo}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Ville et température principale
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meteo.ville,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      meteo.description,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Image.network(
                      meteo.getIconUrl(),
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                    Text(
                      meteo.getTemperatureFormatee(),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 32),
            
            // Détails météo
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _DetailItem(
                  icon: Icons.thermostat,
                  label: 'Ressenti',
                  value: meteo.getRessentiFormatee(),
                ),
                _DetailItem(
                  icon: Icons.water_drop,
                  label: 'Humidité',
                  value: '${meteo.humidite}%',
                ),
                _DetailItem(
                  icon: Icons.air,
                  label: 'Vent',
                  value: meteo.getVitesseVentFormatee(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _DetailItem(
                  icon: Icons.speed,
                  label: 'Pression',
                  value: '${meteo.pression} hPa',
                ),
                _DetailItem(
                  icon: Icons.visibility,
                  label: 'Visibilité',
                  value: meteo.getVisibiliteFormatee(),
                ),
                _DetailItem(
                  icon: Icons.update,
                  label: 'Mis à jour',
                  value: _getHeureFormatee(meteo.timestamp),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getHeureFormatee(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }
}