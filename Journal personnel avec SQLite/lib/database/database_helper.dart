import 'database_service.dart';

// Singleton pour faciliter l'accès
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  late final JournalDatabaseService _dbService;

  DatabaseHelper._internal() {
    _dbService = JournalDatabaseService();
  }

  factory DatabaseHelper() {
    return _instance;
  }

  JournalDatabaseService get db => _dbService;
}