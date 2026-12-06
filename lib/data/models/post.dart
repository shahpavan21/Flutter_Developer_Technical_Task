class Post {
  const Post({
    required this.id,
    required this.title,
    required this.body,
    required this.userId,
    this.tags = const [],
    this.likes = 0,
    this.views = 0,
  });

  final int id;
  final String title;
  final String body;
  final int userId;
  final List<String> tags;
  final int likes;
  final int views;

  factory Post.fromJson(Map<String, dynamic> json) => Post(
        id: (json['id'] as num?)?.toInt() ?? 0,
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        userId: (json['userId'] as num?)?.toInt() ?? 0,
        tags: (json['tags'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        likes: (json['reactions'] is Map
                ? ((json['reactions'] as Map)['likes'] as num?)?.toInt()
                : (json['likes'] as num?)?.toInt()) ??
            0,
        views: (json['views'] as num?)?.toInt() ?? 0,
      );

  factory Post.local({
    required int id,
    required String title,
    required String body,
    required int userId,
  }) => Post(id: id, title: title, body: body, userId: userId);
}
