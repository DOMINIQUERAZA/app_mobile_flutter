import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/entree_journal.dart';

class JournalDatabaseService {
  static final JournalDatabaseService _instance = JournalDatabaseService._internal();
  static Database? _database;

  JournalDatabaseService._internal();

  factory JournalDatabaseService() {
    return _instance;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = await getDatabasesPath();
    final dbPath = join(path, 'journal.db');

    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE entrees(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titre TEXT NOT NULL,
        contenu TEXT NOT NULL,
        humeur TEXT NOT NULL,
        date_creation INTEGER NOT NULL,
        date_modification INTEGER NOT NULL,
        tags TEXT NOT NULL DEFAULT '[]'
      )
    ''');

    // Créer des index pour optimiser les recherches
    await db.execute('CREATE INDEX idx_humeur ON entrees(humeur)');
    await db.execute('CREATE INDEX idx_date_creation ON entrees(date_creation)');
  }

  // Ajouter une entrée
  Future<int> ajouterEntree(EntreeJournal entree) async {
    final db = await database;
    return await db.insert('entrees', entree.toMap());
  }

  // Récupérer toutes les entrées (triées par date décroissante)
  Future<List<EntreeJournal>> getEntrees() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'entrees',
      orderBy: 'date_creation DESC',
    );
    return maps.map((map) => EntreeJournal.fromMap(map)).toList();
  }

  // Récupérer une entrée par ID
  Future<EntreeJournal?> getEntreeParId(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'entrees',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return EntreeJournal.fromMap(maps.first);
    }
    return null;
  }

  // Rechercher par terme (titre ou contenu)
  Future<List<EntreeJournal>> rechercherEntrees(String terme) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'entrees',
      where: 'titre LIKE ? OR contenu LIKE ?',
      whereArgs: ['%$terme%', '%$terme%'],
      orderBy: 'date_creation DESC',
    );
    return maps.map((map) => EntreeJournal.fromMap(map)).toList();
  }

  // Filtrer par humeur
  Future<List<EntreeJournal>> filtrerParHumeur(String humeur) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'entrees',
      where: 'humeur = ?',
      whereArgs: [humeur],
      orderBy: 'date_creation DESC',
    );
    return maps.map((map) => EntreeJournal.fromMap(map)).toList();
  }

  // Filtrer par tag (recherche dans le JSON)
  Future<List<EntreeJournal>> filtrerParTag(String tag) async {
    final db = await database;
    // Récupérer toutes les entrées et filtrer en Dart (plus simple)
    final List<Map<String, dynamic>> maps = await db.query('entrees');
    final entrees = maps.map((map) => EntreeJournal.fromMap(map)).toList();
    return entrees.where((e) => e.tags.contains(tag)).toList();
  }

  // Mettre à jour une entrée
  Future<int> mettreAJour(EntreeJournal entree) async {
    final db = await database;
    return await db.update(
      'entrees',
      entree.toMap(),
      where: 'id = ?',
      whereArgs: [entree.id],
    );
  }

  // Supprimer une entrée
  Future<int> supprimer(int id) async {
    final db = await database;
    return await db.delete(
      'entrees',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Obtenir les statistiques
  Future<Map<String, dynamic>> getStatistiques() async {
    final db = await database;
    final entrees = await getEntrees();
    
    // Nombre total
    final total = entrees.length;
    
    // Nombre par humeur
    final Map<String, int> parHumeur = {};
    for (final humeur in EntreeJournal.humeursDisponibles) {
      parHumeur[humeur] = entrees.where((e) => e.humeur == humeur).length;
    }
    
    // Tag le plus utilisé
    final Map<String, int> tagCount = {};
    for (final entree in entrees) {
      for (final tag in entree.tags) {
        tagCount[tag] = (tagCount[tag] ?? 0) + 1;
      }
    }
    
    String? tagPlusUtilise;
    int maxCount = 0;
    tagCount.forEach((tag, count) {
      if (count > maxCount) {
        maxCount = count;
        tagPlusUtilise = tag;
      }
    });
    
    return {
      'total': total,
      'parHumeur': parHumeur,
      'tagPlusUtilise': tagPlusUtilise,
      'tagCount': maxCount,
    };
  }

  // Exporter en texte
  Future<String> exporterEnTexte() async {
    final entrees = await getEntrees();
    final buffer = StringBuffer();
    buffer.writeln('=' * 50);
    buffer.writeln('MON JOURNAL PERSONNEL');
    buffer.writeln('Date d\'export: ${DateTime.now()}');
    buffer.writeln('=' * 50);
    buffer.writeln();
    
    for (final entree in entrees) {
      buffer.writeln('📝 ${entree.titre}');
      buffer.writeln('📅 ${entree.dateFormatee}');
      buffer.writeln('😊 Humeur: ${entree.humeur} ${entree.humeurEmojiText}');
      if (entree.tags.isNotEmpty) {
        buffer.writeln('🏷️ Tags: ${entree.tags.join(', ')}');
      }
      buffer.writeln('---');
      buffer.writeln(entree.contenu);
      buffer.writeln();
      buffer.writeln('-' * 50);
      buffer.writeln();
    }
    
    buffer.writeln('=' * 50);
    buffer.writeln('STATISTIQUES');
    buffer.writeln('=' * 50);
    final stats = await getStatistiques();
    buffer.writeln('Total d\'entrées: ${stats['total']}');
    buffer.writeln();
    buffer.writeln('Répartition des humeurs:');
    final parHumeur = stats['parHumeur'] as Map<String, int>;
    for (final entry in parHumeur.entries) {
      buffer.writeln('  ${entry.key}: ${entry.value}');
    }
    if (stats['tagPlusUtilise'] != null) {
      buffer.writeln();
      buffer.writeln('Tag le plus utilisé: ${stats['tagPlusUtilise']} (${stats['tagCount']} fois)');
    }
    
    return buffer.toString();
  }

  // Supprimer toutes les entrées (pour reset)
  Future<void> supprimerTout() async {
    final db = await database;
    await db.delete('entrees');
  }
}