class PrevisionData {
  final DateTime date;
  final double temperature;
  final double ressenti;
  final int humidite;
  final String description;
  final String icone;
  final double vitesseVent;

  PrevisionData({
    required this.date,
    required this.temperature,
    required this.ressenti,
    required this.humidite,
    required this.description,
    required this.icone,
    required this.vitesseVent,
  });

  factory PrevisionData.fromJson(Map<String, dynamic> json) {
    return PrevisionData(
      date: DateTime.parse(json['dt_txt']),
      temperature: (json['main']['temp'] as num).toDouble(),
      ressenti: (json['main']['feels_like'] as num).toDouble(),
      humidite: json['main']['humidity'],
      description: json['weather'][0]['description'],
      icone: json['weather'][0]['icon'],
      vitesseVent: (json['wind']['speed'] as num).toDouble(),
    );
  }

  String getIconUrl() {
    return 'https://openweathermap.org/img/wn/$icone@2x.png';
  }

  String getTemperatureFormatee() {
    return '${temperature.toStringAsFixed(1)}°C';
  }

  String getHeure() {
    return '${date.hour.toString().padLeft(2, '0')}:00';
  }

  String getJour() {
    const jours = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    return jours[date.weekday - 1];
  }
}