import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/data/models/post.dart';

void main() {
  test('Post.fromJson maps DummyJSON fields', () {
    final post = Post.fromJson({
      'id': 7, 'title': 'Hello', 'body': 'A test post', 'userId': 2,
      'tags': ['flutter'], 'reactions': {'likes': 12}, 'views': 99,
    });
    expect(post.id, 7);
    expect(post.likes, 12);
    expect(post.tags, ['flutter']);
  });

  test('Post.fromJson safely defaults optional values', () {
    final post = Post.fromJson({'id': 1, 'title': 'T', 'body': 'B', 'userId': 3});
    expect(post.likes, 0);
    expect(post.views, 0);
    expect(post.tags, isEmpty);
  });
}
