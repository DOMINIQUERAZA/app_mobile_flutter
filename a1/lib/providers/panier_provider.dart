import 'package:flutter/material.dart';
import '../models/article.dart';
import '../models/article_panier.dart';

class PanierProvider extends ChangeNotifier {
  final Map<String, ArticlePanier> _articles = {};

  // Liste des articles dans le panier
  List<ArticlePanier> get articles => _articles.values.toList();

  // Nombre total d'articles
  int get nombreTotalArticles {
    return _articles.values.fold(0, (sum, item) => sum + item.quantite);
  }

  // Montant total du panier
  double get montantTotal {
    return _articles.values.fold(0.0, (sum, item) => sum + item.sousTotal);
  }

  // Ajouter un article (si déjà présent, augmenter la quantité)
  void ajouterArticle(Article article) {
    if (_articles.containsKey(article.id)) {
      _articles[article.id]!.quantite++;
    } else {
      _articles[article.id] = ArticlePanier(article: article);
    }
    notifyListeners();
  }

  // Retirer un article (diminuer la quantité ou supprimer si = 0)
  void retirerArticle(String id) {
    if (!_articles.containsKey(id)) return;

    final articlePanier = _articles[id]!;
    if (articlePanier.quantite > 1) {
      articlePanier.quantite--;
    } else {
      _articles.remove(id);
    }
    notifyListeners();
  }

  // Vider complètement le panier
  void viderPanier() {
    _articles.clear();
    notifyListeners();
  }

  // Vérifier si un article est dans le panier
  bool estDansPanier(String id) {
    return _articles.containsKey(id);
  }

  // Obtenir la quantité d'un article dans le panier
  int quantiteDansLePanier(String id) {
    return _articles[id]?.quantite ?? 0;
  }
}