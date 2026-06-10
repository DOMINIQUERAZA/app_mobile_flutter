class MeteoData {
  final String ville;
  final double temperature;
  final double ressenti;
  final int humidite;
  final int pression;
  final String description;
  final String icone;
  final double vitesseVent;
  final int visibilite;
  final DateTime timestamp;

  MeteoData({
    required this.ville,
    required this.temperature,
    required this.ressenti,
    required this.humidite,
    required this.pression,
    required this.description,
    required this.icone,
    required this.vitesseVent,
    required this.visibilite,
    required this.timestamp,
  });

  factory MeteoData.fromJson(Map<String, dynamic> json) {
    return MeteoData(
      ville: json['name'] ?? 'Inconnu',
      temperature: (json['main']['temp'] as num).toDouble(),
      ressenti: (json['main']['feels_like'] as num).toDouble(),
      humidite: json['main']['humidity'],
      pression: json['main']['pressure'],
      description: json['weather'][0]['description'],
      icone: json['weather'][0]['icon'],
      vitesseVent: (json['wind']['speed'] as num).toDouble(),
      visibilite: json['visibility'] ?? 10000,
      timestamp: DateTime.now(),
    );
  }

  String getIconUrl() {
    return 'https://openweathermap.org/img/wn/$icone@2x.png';
  }

  String getTemperatureFormatee() {
    return '${temperature.toStringAsFixed(1)}°C';
  }

  String getRessentiFormatee() {
    return '${ressenti.toStringAsFixed(1)}°C';
  }

  String getVitesseVentFormatee() {
    return '${vitesseVent.toStringAsFixed(1)} km/h';
  }

  String getVisibiliteFormatee() {
    return '${(visibilite / 1000).toStringAsFixed(1)} km';
  }

  Map<String, dynamic> toJson() {
    return {
      'ville': ville,
      'temperature': temperature,
      'ressenti': ressenti,
      'humidite': humidite,
      'pression': pression,
      'description': description,
      'icone': icone,
      'vitesseVent': vitesseVent,
      'visibilite': visibilite,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}