import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/entree_journal.dart';
import '../providers/journal_provider.dart';
import '../widgets/humeur_selector.dart';
import '../widgets/tag_chip.dart';

class NouvelleEntreePage extends StatefulWidget {
  const NouvelleEntreePage({Key? key}) : super(key: key);

  @override
  State<NouvelleEntreePage> createState() => _NouvelleEntreePageState();
}

class _NouvelleEntreePageState extends State<NouvelleEntreePage> {
  final _formKey = GlobalKey<FormState>();
  final _titreController = TextEditingController();
  final _contenuController = TextEditingController();
  final _tagController = TextEditingController();
  
  String _selectedHumeur = 'neutre';
  final List<String> _tags = [];
  
  @override
  void dispose() {
    _titreController.dispose();
    _contenuController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _ajouterTag() {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  void _supprimerTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
  }

  Future<void> _sauvegarder() async {
    if (!_formKey.currentState!.validate()) return;
    
    final now = DateTime.now();
    final entree = EntreeJournal(
      titre: _titreController.text.trim(),
      contenu: _contenuController.text.trim(),
      humeur: _selectedHumeur,
      dateCreation: now,
      dateModification: now,
      tags: List.from(_tags),
    );
    
    await context.read<JournalProvider>().ajouterEntree(entree);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Entrée ajoutée avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle entrée'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _sauvegarder,
            child: const Text(
              'Sauvegarder',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Titre
              TextFormField(
                controller: _titreController,
                decoration: InputDecoration(
                  labelText: 'Titre',
                  hintText: 'Donnez un titre à votre entrée...',
                  prefixIcon: const Icon(Icons.title),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Le titre est requis';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Humeur
              HumeurSelector(
                selectedHumeur: _selectedHumeur,
                onHumeurSelected: (humeur) {
                  setState(() {
                    _selectedHumeur = humeur;
                  });
                },
              ),
              const SizedBox(height: 16),
              
              // Tags
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tags',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _tagController,
                          decoration: InputDecoration(
                            hintText: 'Ajouter un tag...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          onSubmitted: (_) => _ajouterTag(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _ajouterTag,
                        icon: const Icon(Icons.add_circle, color: Colors.indigo),
                        iconSize: 32,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _tags.map((tag) => TagChip(
                      tag: tag,
                      onDelete: () => _supprimerTag(tag),
                    )).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Contenu
              TextFormField(
                controller: _contenuController,
                decoration: InputDecoration(
                  labelText: 'Contenu',
                  hintText: 'Écrivez ce que vous ressentez...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 10,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Le contenu est requis';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}