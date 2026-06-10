import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meteo_data.dart';
import '../models/prevision_data.dart';
import '../services/meteo_service.dart';
import '../services/historique_service.dart';
import '../widgets/meteo_card.dart';
import '../widgets/prevision_card.dart';
import '../widgets/historique_widget.dart';

class MeteoPage extends StatefulWidget {
  const MeteoPage({Key? key}) : super(key: key);

  @override
  State<MeteoPage> createState() => _MeteoPageState();
}

class _MeteoPageState extends State<MeteoPage> {
  final TextEditingController _searchController = TextEditingController();
  late MeteoService _meteoService;
  late HistoriqueService _historiqueService;
  
  List<String> _historique = [];
  AsyncSnapshot<(MeteoData?, List<PrevisionData>?)>? _snapshot;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    // Récupérer la clé API depuis --dart-define
    const apiKey = String.fromEnvironment('WEATHER_API_KEY');
    
    if (apiKey.isEmpty) {
      _showErrorDialog('Clé API manquante. Veuillez configurer --dart-define=WEATHER_API_KEY');
    }

    _meteoService = MeteoService(apiKey: apiKey);
    _historiqueService = HistoriqueService();
    
    await _chargerHistorique();
    
    // Recherche par défaut
    _rechercherVille('Antananarivo');
  }

  Future<void> _chargerHistorique() async {
    final historique = await _historiqueService.getHistorique();
    setState(() {
      _historique = historique;
    });
  }

  Future<void> _rechercherVille(String ville) async {
    if (ville.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _snapshot = null;
    });

    try {
      final (meteo, previsions) = await _meteoService.getMeteoComplet(ville);
      
      await _historiqueService.ajouterVille(ville);
      await _chargerHistorique();

      setState(() {
        _snapshot = AsyncSnapshot.withData(
          ConnectionState.done,
          (meteo, previsions),
        );
        _isLoading = false;
        _searchController.clear();
      });
    } catch (e) {
      setState(() {
        _snapshot = AsyncSnapshot.withError(
          ConnectionState.done,
          e.toString(),
        );
        _isLoading = false;
      });
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Erreur'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Météo'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Barre de recherche
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Entrez un nom de ville...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    onSubmitted: (value) => _rechercherVille(value),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _rechercherVille(_searchController.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Go'),
                ),
              ],
            ),
            
            // Historique
            HistoriqueWidget(
              historique: _historique,
              onVilleSelected: (ville) => _rechercherVille(ville),
              onClear: () async {
                await _historiqueService.viderHistorique();
                await _chargerHistorique();
              },
            ),
            
            const SizedBox(height: 16),
            
            // Contenu principal
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Chargement des données météo...'),
          ],
        ),
      );
    }

    if (_snapshot == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_queue, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Recherchez une ville pour voir la météo',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (_snapshot!.hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              _snapshot!.error.toString(),
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _rechercherVille(_searchController.text),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    final (meteo, previsions) = _snapshot!.data as (MeteoData?, List<PrevisionData>?);
    
    if (meteo == null) {
      return const Center(
        child: Text('Aucune donnée disponible'),
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          MeteoCard(meteo: meteo),
          const SizedBox(height: 24),
          if (previsions != null && previsions.isNotEmpty) ...[
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Prévisions 5 jours',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: previsions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return PrevisionCard(prevision: previsions[index]);
                },
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}