class Post {
  final int? id;
  final int userId;
  final String titre;
  final String corps;

  const Post({
    this.id,
    required this.userId,
    required this.titre,
    required this.corps,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      userId: json['userId'],
      titre: json['title'],
      corps: json['body'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': titre,
      'body': corps,
    };
  }

  Post copyWith({
    int? id,
    int? userId,
    String? titre,
    String? corps,
  }) {
    return Post(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      titre: titre ?? this.titre,
      corps: corps ?? this.corps,
    );
  }
}