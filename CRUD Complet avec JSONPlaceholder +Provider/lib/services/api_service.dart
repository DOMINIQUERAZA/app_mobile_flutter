import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  // GET /posts - Récupérer les 10 premiers posts
  Future<List<Post>> getPosts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/posts'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        // Prendre seulement les 10 premiers posts
        return data.take(10).map((json) => Post.fromJson(json)).toList();
      } else {
        throw Exception('Erreur ${response.statusCode}: Impossible de charger les posts');
      }
    } catch (e) {
      throw Exception('Erreur réseau: ${e.toString()}');
    }
  }

  // POST /posts - Ajouter un nouveau post
  Future<Post> addPost(Post post) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/posts'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(post.toJson()),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return Post.fromJson(data);
      } else {
        throw Exception('Erreur ${response.statusCode}: Impossible d\'ajouter le post');
      }
    } catch (e) {
      throw Exception('Erreur réseau: ${e.toString()}');
    }
  }

  // PUT /posts/{id} - Modifier un post existant
  Future<Post> updatePost(Post post) async {
    if (post.id == null) {
      throw Exception('ID du post requis pour la modification');
    }

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/posts/${post.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(post.toJson()),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Post.fromJson(data);
      } else {
        throw Exception('Erreur ${response.statusCode}: Impossible de modifier le post');
      }
    } catch (e) {
      throw Exception('Erreur réseau: ${e.toString()}');
    }
  }

  // DELETE /posts/{id} - Supprimer un post
  Future<void> deletePost(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/posts/$id'),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Erreur ${response.statusCode}: Impossible de supprimer le post');
      }
    } catch (e) {
      throw Exception('Erreur réseau: ${e.toString()}');
    }
  }
}