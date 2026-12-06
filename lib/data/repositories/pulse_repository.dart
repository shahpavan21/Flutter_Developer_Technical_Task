import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../models/comment.dart';
import '../models/post.dart';
import '../models/user.dart';

class PulseRepository {
  PulseRepository(this.client, this.storage);
  final ApiClient client;
  final TokenStorage storage;
  final List<Post> _createdPosts = [];

  Future<(String, String)> login(String username, String password) async {
    final response = await client.dio.post('/auth/login', data: {
      'username': username,
      'password': password,
      'expiresInMins': 30,
    });
    final data = response.data as Map<String, dynamic>;
    final access = (data['accessToken'] ?? data['token']) as String;
    final refresh = data['refreshToken'] as String?;
    await storage.saveTokens(accessToken: access, refreshToken: refresh);
    return (access, refresh ?? '');
  }

  Future<User> currentUser() async {
    final response = await client.dio.get('/auth/me');
    return User.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> logout() => storage.clear();

  Future<List<Post>> getPosts({required int skip, int limit = 10}) async {
    final response = await client.dio.get('/posts', queryParameters: {'limit': limit, 'skip': skip});
    final list = response.data['posts'] as List<dynamic>;
    final serverPosts = list.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
    if (skip == 0) return [..._createdPosts.reversed, ...serverPosts];
    return serverPosts;
  }

  Future<List<Post>> searchPosts(String query) async {
    final response = await client.dio.get('/posts/search', queryParameters: {'q': query, 'limit': 100});
    final list = response.data['posts'] as List<dynamic>;
    final serverPosts = list.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
    final localMatches = _createdPosts.where((post) =>
      post.title.toLowerCase().contains(query.toLowerCase()) ||
      post.body.toLowerCase().contains(query.toLowerCase()));
    return [...localMatches.toList().reversed, ...serverPosts];
  }

  Future<Post> getPost(int id) async {
    final response = await client.dio.get('/posts/$id');
    return Post.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<Comment>> getComments(int id) async {
    final response = await client.dio.get('/posts/$id/comments');
    return (response.data['comments'] as List<dynamic>)
        .map((e) => Comment.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<User> getUser(int id) async {
    final response = await client.dio.get('/users/$id');
    return User.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<Post>> getUserPosts(int id) async {
    final response = await client.dio.get('/posts/user/$id');
    return (response.data['posts'] as List<dynamic>)
        .map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Post> createPost({
    required String title,
    required String body,
    required int userId,
  }) async {
    final response = await client.dio.post('/posts/add', data: {
      'title': title,
      'body': body,
      'userId': userId,
    });
    final created = Post.fromJson(response.data as Map<String, dynamic>);
    _createdPosts.add(created);
    return created;
  }

  String errorMessage(Object error) => client.messageFor(error);
}
