import 'package:flutter/material.dart';
import 'package:journal_personnel/widgets/humeur_selector.dart';
import 'package:journal_personnel/widgets/tag_chip.dart';
import 'package:provider/provider.dart';
import '../models/entree_journal.dart';
import '../providers/journal_provider.dart';
import '../widgets/confirmation_dialog.dart';
import 'nouvelle_entree_page.dart';

class DetailEntreePage extends StatefulWidget {
  final EntreeJournal entree;

  const DetailEntreePage({Key? key, required this.entree}) : super(key: key);

  @override
  State<DetailEntreePage> createState() => _DetailEntreePageState();
}

class _DetailEntreePageState extends State<DetailEntreePage> {
  late EntreeJournal _entree;

  @override
  void initState() {
    super.initState();
    _entree = widget.entree;
  }

  Future<void> _supprimer() async {
    final confirmed = await showConfirmationDialog(
      context,
      titre: 'Supprimer l\'entrée',
      message: 'Voulez-vous vraiment supprimer cette entrée ?',
    );
    
    if (confirmed) {
      await context.read<JournalProvider>().supprimerEntree(_entree.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Entrée supprimée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    }
  }

  Future<void> _modifier() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ModifierEntreePage(entree: _entree),
      ),
    );
    if (result == true) {
      // Recharger l'entrée mise à jour
      final provider = context.read<JournalProvider>();
      await provider.chargerEntrees();
      final updated = provider.entrees.firstWhere(
        (e) => e.id == _entree.id,
        orElse: () => _entree,
      );
      setState(() {
        _entree = updated;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_entree.titre),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _modifier,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _supprimer,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec humeur et date
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _entree.humeurColor.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    _entree.humeurEmojiText,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Humeur: ${_entree.humeur}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Créé le ${_entree.dateFormatee}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      if (_entree.dateCreation != _entree.dateModification)
                        Text(
                          'Modifié le ${_entree.dateModification.day}/${_entree.dateModification.month}/${_entree.dateModification.year}',
                          style: TextStyle(color: Colors.grey[500], fontSize: 11),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Tags
            if (_entree.tags.isNotEmpty) ...[
              const Text(
                'Tags',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _entree.tags.map((tag) => Chip(
                  label: Text(tag),
                  backgroundColor: Colors.blue.withOpacity(0.1),
                )).toList(),
              ),
              const SizedBox(height: 24),
            ],
            
            // Contenu
            const Text(
              'Contenu',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _entree.contenu,
                style: const TextStyle(height: 1.5, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Page de modification (réutilise le formulaire)
class ModifierEntreePage extends StatefulWidget {
  final EntreeJournal entree;

  const ModifierEntreePage({Key? key, required this.entree}) : super(key: key);

  @override
  State<ModifierEntreePage> createState() => _ModifierEntreePageState();
}

class _ModifierEntreePageState extends State<ModifierEntreePage> {
  late final TextEditingController _titreController;
  late final TextEditingController _contenuController;
  late final TextEditingController _tagController;
  late String _selectedHumeur;
  late List<String> _tags;

  @override
  void initState() {
    super.initState();
    _titreController = TextEditingController(text: widget.entree.titre);
    _contenuController = TextEditingController(text: widget.entree.contenu);
    _tagController = TextEditingController();
    _selectedHumeur = widget.entree.humeur;
    _tags = List.from(widget.entree.tags);
  }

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
    final entreeModifiee = widget.entree.copyWith(
      titre: _titreController.text.trim(),
      contenu: _contenuController.text.trim(),
      humeur: _selectedHumeur,
      dateModification: DateTime.now(),
      tags: List.from(_tags),
    );
    
    await context.read<JournalProvider>().modifierEntree(entreeModifiee);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Entrée modifiée avec succès'),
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
        title: const Text('Modifier l\'entrée'),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _titreController,
              decoration: InputDecoration(
                labelText: 'Titre',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            HumeurSelector(
              selectedHumeur: _selectedHumeur,
              onHumeurSelected: (humeur) => setState(() => _selectedHumeur = humeur),
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tags', style: TextStyle(fontWeight: FontWeight.bold)),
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
                        ),
                        onSubmitted: (_) => _ajouterTag(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _ajouterTag,
                      icon: const Icon(Icons.add_circle, color: Colors.indigo),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _tags.map((tag) => TagChip(
                    tag: tag,
                    onDelete: () => _supprimerTag(tag),
                  )).toList(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _contenuController,
              decoration: InputDecoration(
                labelText: 'Contenu',
                alignLabelWithHint: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              maxLines: 10,
            ),
          ],
        ),
      ),
    );
  }
}