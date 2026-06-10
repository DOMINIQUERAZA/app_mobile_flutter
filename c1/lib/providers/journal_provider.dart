import 'package:flutter/material.dart';
import '../models/entree_journal.dart';
import '../database/database_helper.dart';

class JournalProvider extends ChangeNotifier {
  final _db = DatabaseHelper().db;
  
  List<EntreeJournal> _entrees = [];
  String _filtreHumeur = '';
  String _rechercheTerme = '';
  bool _isLoading = false;

  List<EntreeJournal> get entrees => _entrees;
  List<EntreeJournal> get entreesFiltrees {
    List<EntreeJournal> result = _entrees;
    
    if (_rechercheTerme.isNotEmpty) {
      result = result.where((e) =>
        e.titre.toLowerCase().contains(_rechercheTerme.toLowerCase()) ||
        e.contenu.toLowerCase().contains(_rechercheTerme.toLowerCase())
      ).toList();
    }
    
    if (_filtreHumeur.isNotEmpty) {
      result = result.where((e) => e.humeur == _filtreHumeur).toList();
    }
    
    return result;
  }
  
  String get filtreHumeur => _filtreHumeur;
  String get rechercheTerme => _rechercheTerme;
  bool get isLoading => _isLoading;

  Future<void> chargerEntrees() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _entrees = await _db.getEntrees();
    } catch (e) {
      debugPrint('Erreur chargement: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFiltreHumeur(String humeur) {
    if (_filtreHumeur == humeur) {
      _filtreHumeur = '';
    } else {
      _filtreHumeur = humeur;
    }
    notifyListeners();
  }

  void setRechercheTerme(String terme) {
    _rechercheTerme = terme;
    notifyListeners();
  }

  void resetFiltres() {
    _filtreHumeur = '';
    _rechercheTerme = '';
    notifyListeners();
  }

  Future<void> ajouterEntree(EntreeJournal entree) async {
    await _db.ajouterEntree(entree);
    await chargerEntrees();
  }

  Future<void> modifierEntree(EntreeJournal entree) async {
    await _db.mettreAJour(entree);
    await chargerEntrees();
  }

  Future<void> supprimerEntree(int id) async {
    await _db.supprimer(id);
    await chargerEntrees();
  }

  Future<Map<String, dynamic>> getStatistiques() async {
    return await _db.getStatistiques();
  }

  Future<String> exporterJournal() async {
    return await _db.exporterEnTexte();
  }
}