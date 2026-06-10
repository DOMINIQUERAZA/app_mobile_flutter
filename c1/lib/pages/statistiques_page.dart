import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/entree_journal.dart';
import '../providers/journal_provider.dart';

class StatistiquesPage extends StatefulWidget {
  const StatistiquesPage({Key? key}) : super(key: key);

  @override
  State<StatistiquesPage> createState() => _StatistiquesPageState();
}

class _StatistiquesPageState extends State<StatistiquesPage> {
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _chargerStats();
  }

  Future<void> _chargerStats() async {
    setState(() => _isLoading = true);
    final stats = await context.read<JournalProvider>().getStatistiques();
    setState(() {
      _stats = stats;
      _isLoading = false;
    });
  }

  Future<void> _exporter() async {
    final texte = await context.read<JournalProvider>().exporterJournal();
    await Share.share(texte, subject: 'Mon Journal Personnel');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _exporter,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Carte total
                  _StatCard(
                    icon: Icons.article,
                    title: 'Total des entrées',
                    value: '${_stats['total']}',
                    color: Colors.indigo,
                  ),
                  const SizedBox(height: 16),

                  // Graphique des humeurs
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Répartition des humeurs',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildHumeurChart(),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Tag le plus utilisé
                  if (_stats['tagPlusUtilise'] != null)
                    _StatCard(
                      icon: Icons.local_offer,
                      title: 'Tag le plus utilisé',
                      value:
                          '${_stats['tagPlusUtilise']} (${_stats['tagCount']}x)',
                      color: Colors.orange,
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildHumeurChart() {
    final Map<String, int> parHumeur = _stats['parHumeur'] ?? {};
    final maxCount = parHumeur.values.isEmpty
        ? 1
        : parHumeur.values.reduce((a, b) => a > b ? a : b);

    return Column(
      children: EntreeJournal.humeursDisponibles.map((humeur) {
        final count = parHumeur[humeur] ?? 0;
        final double percentage = maxCount > 0 ? count / maxCount : 0;
        final emoji = EntreeJournal.humeurEmoji[humeur] ?? '📝';
        final couleur = EntreeJournal.humeurCouleur[humeur] ?? Colors.grey;

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('$emoji $humeur', style: const TextStyle(fontSize: 14)),
                  const Spacer(),
                  Text('$count',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: percentage,
                  backgroundColor: Colors.grey[200],
                  color: couleur,
                  minHeight: 12,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
