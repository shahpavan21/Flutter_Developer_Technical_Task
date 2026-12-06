import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/data/models/post.dart';
import 'package:pulse/shared/widgets/post_card.dart';

void main() {
  testWidgets('post card displays title, preview and engagement metrics', (tester) async {
    const post = Post(
      id: 1,
      title: 'A Flutter community update',
      body: 'This is a sample post body for the Pulse feed card.',
      userId: 2,
      tags: ['flutter'],
      likes: 14,
      views: 120,
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PostCard(post: post, onTap: () {}),
      ),
    ));

    expect(find.text('A Flutter community update'), findsOneWidget);
    expect(find.textContaining('This is a sample post body'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
  });
}
