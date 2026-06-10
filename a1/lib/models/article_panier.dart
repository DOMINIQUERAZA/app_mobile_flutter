import 'article.dart';

class ArticlePanier {
  final Article article;
  int quantite;

  ArticlePanier({
    required this.article,
    this.quantite = 1,
  });

  double get sousTotal => article.prix * quantite;
}