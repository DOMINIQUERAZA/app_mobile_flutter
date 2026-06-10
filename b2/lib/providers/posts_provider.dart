import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/api_service.dart';

class PostsProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Post> _posts = [];
  bool _isLoading = false;
  String? _erreur;
  String _filtreRecherche = '';

  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get erreur => _erreur;
  String get filtreRecherche => _filtreRecherche;

  // Posts filtrés par recherche locale
  List<Post> get postsFiltres {
    if (_filtreRecherche.isEmpty) {
      return _posts;
    }
    return _posts.where((post) {
      return post.titre
          .toLowerCase()
          .contains(_filtreRecherche.toLowerCase());
    }).toList();
  }

  // Mettre à jour le filtre de recherche
  void setFiltreRecherche(String filtre) {
    _filtreRecherche = filtre;
    notifyListeners();
  }

  // Charger les posts depuis l'API
  Future<void> chargerPosts() async {
    _isLoading = true;
    _erreur = null;
    notifyListeners();

    try {
      _posts = await _apiService.getPosts();
      _erreur = null;
    } catch (e) {
      _erreur = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Ajouter un post (optimistic update)
  Future<void> ajouterPost(Post post) async {
    // Optimistic update: ajouter immédiatement en local
    final nouveauPost = Post(
      id: DateTime.now().millisecondsSinceEpoch, // ID temporaire
      userId: post.userId,
      titre: post.titre,
      corps: post.corps,
    );
    
    _posts.insert(0, nouveauPost);
    notifyListeners();

    try {
      final postCree = await _apiService.addPost(post);
      
      // Remplacer le post temporaire par le vrai post de l'API
      final index = _posts.indexWhere((p) => p.id == nouveauPost.id);
      if (index != -1) {
        _posts[index] = postCree;
      }
      notifyListeners();
    } catch (e) {
      // En cas d'erreur, annuler l'optimistic update
      _posts.removeWhere((p) => p.id == nouveauPost.id);
      _erreur = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Modifier un post (optimistic update)
  Future<void> modifierPost(Post postModifie) async {
    final index = _posts.indexWhere((p) => p.id == postModifie.id);
    if (index == -1) return;

    final ancienPost = _posts[index];
    
    // Optimistic update
    _posts[index] = postModifie;
    notifyListeners();

    try {
      final postMisAJour = await _apiService.updatePost(postModifie);
      _posts[index] = postMisAJour;
      notifyListeners();
    } catch (e) {
      // En cas d'erreur, restaurer l'ancienne version
      _posts[index] = ancienPost;
      _erreur = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Supprimer un post (optimistic update)
  Future<void> supprimerPost(int id) async {
    final index = _posts.indexWhere((p) => p.id == id);
    if (index == -1) return;

    final postSupprime = _posts[index];
    
    // Optimistic update
    _posts.removeAt(index);
    notifyListeners();

    try {
      await _apiService.deletePost(id);
    } catch (e) {
      // En cas d'erreur, restaurer le post
      _posts.insert(index, postSupprime);
      _erreur = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Obtenir un post par son ID
  Post? getPostById(int id) {
    try {
      return _posts.firstWhere((post) => post.id == id);
    } catch (e) {
      return null;
    }
  }
}