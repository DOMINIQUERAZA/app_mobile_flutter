import 'package:shared_preferences/shared_preferences.dart';

class HistoriqueService {
  static const String _cleHistorique = 'historique_villes';
  static const int _maxHistorique = 5;

  Future<List<String>> getHistorique() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_cleHistorique) ?? [];
  }

  Future<void> ajouterVille(String ville) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> historique = prefs.getStringList(_cleHistorique) ?? [];
    
    // Supprimer l'entrée si elle existe déjà
    historique.removeWhere((v) => v.toLowerCase() == ville.toLowerCase());
    
    // Ajouter en tête
    historique.insert(0, ville);
    
    // Garder seulement les 5 dernières
    if (historique.length > _maxHistorique) {
      historique = historique.sublist(0, _maxHistorique);
    }
    
    await prefs.setStringList(_cleHistorique, historique);
  }

  Future<void> viderHistorique() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cleHistorique);
  }
}