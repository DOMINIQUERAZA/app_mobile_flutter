import 'package:flutter/material.dart';
import 'package:journal_personnel/pages/nouvelle_entree_page.dart';
import 'package:provider/provider.dart';
import '../providers/journal_provider.dart';
import '../models/entree_journal.dart';
import '../widgets/humeur_chip.dart';
import 'detail_entree_page.dart';
import 'statistiques_page.dart';

class JournalListePage extends StatefulWidget {
  const JournalListePage({Key? key}) : super(key: key);

  @override
  State<JournalListePage> createState() => _JournalListePageState();
}

class _JournalListePageState extends State<JournalListePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<JournalProvider>().chargerEntrees();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Journal'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StatistiquesPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher une entrée...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Consumer<JournalProvider>(
                  builder: (context, provider, _) {
                    if (provider.rechercheTerme.isNotEmpty) {
                      return IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          provider.setRechercheTerme('');
                        },
                      );
                    }
                    return const SizedBox();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              onChanged: (value) {
                context.read<JournalProvider>().setRechercheTerme(value);
              },
            ),
          ),
          
          // Filtres humeurs
          Consumer<JournalProvider>(
            builder: (context, provider, child) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    ...EntreeJournal.humeursDisponibles.map((humeur) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: HumeurChip(
                          humeur: humeur,
                          isSelected: provider.filtreHumeur == humeur,
                          onTap: () => provider.setFiltreHumeur(humeur),
                        ),
                      );
                    }),
                    if (provider.filtreHumeur.isNotEmpty || provider.rechercheTerme.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          provider.resetFiltres();
                        },
                        child: const Text('Effacer filtres'),
                      ),
                  ],
                ),
              );
            },
          ),
          
          const SizedBox(height: 8),
          
          // Liste des entrées
          Expanded(
            child: Consumer<JournalProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                final entrees = provider.entreesFiltrees;
                
                if (entrees.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.article_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          provider.rechercheTerme.isNotEmpty || provider.filtreHumeur.isNotEmpty
                              ? 'Aucune entrée ne correspond'
                              : 'Aucune entrée pour le moment\nAppuyez sur + pour en créer une',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }
                
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: entrees.length,
                  itemBuilder: (context, index) {
                    final entree = entrees[index];
                    return _EntreeCard(entree: entree);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NouvelleEntreePage()),
          );
          if (result == true) {
            context.read<JournalProvider>().chargerEntrees();
          }
        },
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _EntreeCard extends StatelessWidget {
  final EntreeJournal entree;

  const _EntreeCard({required this.entree});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailEntreePage(entree: entree),
            ),
          );
          if (result == true) {
            context.read<JournalProvider>().chargerEntrees();
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    entree.humeurEmojiText,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      entree.titre,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    entree.dateCourte,
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                entree.contenu,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[600]),
              ),
              if (entree.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: entree.tags.map((tag) => Chip(
                    label: Text(tag, style: const TextStyle(fontSize: 11)),
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    backgroundColor: Colors.blue.withOpacity(0.1),
                  )).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}