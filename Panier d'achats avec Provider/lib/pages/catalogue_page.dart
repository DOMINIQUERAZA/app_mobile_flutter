import 'package:flutter/material.dart';
import 'package:panier_achats/pages/panier_page.dart';
import 'package:panier_achats/widgets/badge_anime.dart';
import 'package:provider/provider.dart';
import '../models/article.dart';
import '../providers/panier_provider.dart';

class CataloguePage extends StatelessWidget {
  // Liste des 6 articles fictifs
  final List<Article> articles = [
    Article(
      id: '1',
      nom: 'Smartphone X10',
      prix: 599.99,
      imageUrl: 'https://picsum.photos/id/0/200/200',
      categorie: 'Électronique',
    ),
    Article(
      id: '2',
      nom: 'Casque Audio Pro',
      prix: 89.99,
      imageUrl: 'https://picsum.photos/id/1/200/200',
      categorie: 'Accessoires',
    ),
    Article(
      id: '3',
      nom: 'Montre Connectée',
      prix: 249.99,
      imageUrl: 'https://picsum.photos/id/2/200/200',
      categorie: 'Montres',
    ),
    Article(
      id: '4',
      nom: 'Sac à Dos Urbain',
      prix: 49.99,
      imageUrl: 'https://picsum.photos/id/3/200/200',
      categorie: 'Mode',
    ),
    Article(
      id: '5',
      nom: 'Enceinte Bluetooth',
      prix: 79.99,
      imageUrl: 'https://picsum.photos/id/4/200/200',
      categorie: 'Audio',
    ),
    Article(
      id: '6',
      nom: 'Laptop Ultra Slim',
      prix: 1299.99,
      imageUrl: 'https://picsum.photos/id/5/200/200',
      categorie: 'Électronique',
    ),
  ];

  CataloguePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalogue'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          // Badge sur l'icône panier
          Consumer<PanierProvider>(
            builder: (context, panierProvider, child) {
              return BadgeAnime(
                nombre: panierProvider.nombreTotalArticles,
                child: IconButton(
                  icon: const Icon(Icons.shopping_cart),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PanierPage(),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.7,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: articles.length,
          itemBuilder: (context, index) {
            final article = articles[index];
            return _ArticleCard(article: article);
          },
        ),
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  final Article article;

  const _ArticleCard({required this.article});

  @override
  Widget build(BuildContext context) {
    final panierProvider = context.watch<PanierProvider>();
    final estDansPanier = panierProvider.estDansPanier(article.id);
    final quantite = panierProvider.quantiteDansLePanier(article.id);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 2,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.network(
                article.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.image_not_supported, size: 50),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article.nom,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${article.prix.toStringAsFixed(2)} €',
                        style: TextStyle(
                          color: Colors.green[700],
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (estDansPanier)
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, size: 20),
                          onPressed: () => context
                              .read<PanierProvider>()
                              .retirerArticle(article.id),
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                        ),
                        Container(
                          width: 30,
                          alignment: Alignment.center,
                          child: Text(
                            '$quantite',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add, size: 20),
                          onPressed: () => context
                              .read<PanierProvider>()
                              .ajouterArticle(article),
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                        ),
                      ],
                    )
                  else
                    ElevatedButton(
                      onPressed: () => context
                          .read<PanierProvider>()
                          .ajouterArticle(article),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 32),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Ajouter', style: TextStyle(fontSize: 12)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}