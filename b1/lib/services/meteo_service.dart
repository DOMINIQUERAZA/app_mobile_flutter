import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meteo_data.dart';
import '../models/prevision_data.dart';

class MeteoService {
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';
  final String apiKey;

  MeteoService({required this.apiKey});

  // Obtenir la météo actuelle
  Future<MeteoData> getMeteo(String ville) async {
    final url = Uri.parse(
      '$baseUrl/weather?q=$ville&appid=$apiKey&units=metric&lang=fr',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return MeteoData.fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('Ville introuvable');
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('SocketException')) {
        throw Exception('Pas de connexion internet');
      }
      rethrow;
    }
  }

  // Obtenir les prévisions sur 5 jours
  Future<List<PrevisionData>> getPrevisions(String ville) async {
    final url = Uri.parse(
      '$baseUrl/forecast?q=$ville&appid=$apiKey&units=metric&lang=fr',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> list = data['list'];
        
        // Filtrer pour avoir une prévision par jour (à midi)
        final Map<String, PrevisionData> previsionsParJour = {};
        
        for (var item in list) {
          final date = DateTime.parse(item['dt_txt']);
          final dateKey = '${date.year}-${date.month}-${date.day}';
          
          // Garder la prévision la plus proche de midi
          if (!previsionsParJour.containsKey(dateKey) || 
              (date.hour >= 12 && date.hour <= 15)) {
            previsionsParJour[dateKey] = PrevisionData.fromJson(item);
          }
        }
        
        // Retourner les 5 prochains jours
        return previsionsParJour.values.take(5).toList();
      } else if (response.statusCode == 404) {
        throw Exception('Ville introuvable');
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('SocketException')) {
        throw Exception('Pas de connexion internet');
      }
      rethrow;
    }
  }

  // Recherche avec les deux appels simultanément
  Future<(MeteoData, List<PrevisionData>)> getMeteoComplet(String ville) async {
    final results = await Future.wait([
      getMeteo(ville),
      getPrevisions(ville),
    ]);
    return (results[0] as MeteoData, results[1] as List<PrevisionData>);
  }
}