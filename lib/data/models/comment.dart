class Comment {
  const Comment({required this.id, required this.body, required this.username});
  final int id;
  final String body;
  final String username;

  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
        id: (json['id'] as num?)?.toInt() ?? 0,
        body: json['body'] as String? ?? '',
        username: (json['user'] as Map<String, dynamic>?)?['username'] as String? ?? 'User',
      );
}
