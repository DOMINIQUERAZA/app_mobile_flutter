import 'package:blog_posts/pages/post_form_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/posts_provider.dart';
import '../widgets/post_card.dart';
import 'post_detail_page.dart';

class PostsListePage extends StatefulWidget {
  const PostsListePage({Key? key}) : super(key: key);

  @override
  State<PostsListePage> createState() => _PostsListePageState();
}

class _PostsListePageState extends State<PostsListePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Charger les posts au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostsProvider>().chargerPosts();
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
        title: const Text('Blog Posts'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un post par titre...',
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                filled: true,
                fillColor: Colors.white.withOpacity(0.2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                hintStyle: const TextStyle(color: Colors.white70),
              ),
              style: const TextStyle(color: Colors.white),
              onChanged: (value) {
                context.read<PostsProvider>().setFiltreRecherche(value);
              },
            ),
          ),
        ),
      ),
      body: Consumer<PostsProvider>(
        builder: (context, provider, child) {
          // État de chargement
          if (provider.isLoading && provider.posts.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Chargement des posts...'),
                ],
              ),
            );
          }

          // État d'erreur
          if (provider.erreur != null && provider.posts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    provider.erreur!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.chargerPosts(),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          // Liste des posts
          final postsFiltres = provider.postsFiltres;
          
          if (postsFiltres.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inbox, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    provider.filtreRecherche.isEmpty
                        ? 'Aucun post disponible'
                        : 'Aucun post ne correspond à la recherche',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  if (provider.filtreRecherche.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        _searchController.clear();
                        provider.setFiltreRecherche('');
                      },
                      child: const Text('Effacer la recherche'),
                    ),
                  ],
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.chargerPosts(),
            child: ListView.builder(
              itemCount: postsFiltres.length,
              itemBuilder: (context, index) {
                final post = postsFiltres[index];
                return PostCard(
                  post: post,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PostDetailPage(postId: post.id!),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PostFormPage(),
            ),
          );
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
    );
  }
}