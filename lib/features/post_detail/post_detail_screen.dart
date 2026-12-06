import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/comment.dart';
import '../../data/models/post.dart';
import '../../data/models/user.dart';
import '../../providers.dart';
import '../../shared/widgets/avatar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({super.key, required this.postId});
  final int postId;
  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  Post? _post;
  User? _author;
  List<Comment> _comments = [];
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(repositoryProvider);
      final post = await repo.getPost(widget.postId);
      final results = await Future.wait([repo.getUser(post.userId), repo.getComments(post.id)]);
      if (!mounted) return;
      setState(() {
        _post = post;
        _author = results[0] as User;
        _comments = results[1] as List<Comment>;
      });
    } catch (e) {
      if (mounted) setState(() => _error = ref.read(repositoryProvider).errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Post')),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
            ? Center(child: Text(_error!))
            : ListView(padding: const EdgeInsets.all(16), children: [
                Text(_post!.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                InkWell(
                  onTap: () => context.push('/profile/${_author!.id}'),
                  child: Row(children: [
                    UserAvatar(imageUrl: _author!.image, name: _author!.fullName),
                    const SizedBox(width: 10),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_author!.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('@${_author!.username}', style: Theme.of(context).textTheme.bodySmall),
                    ]),
                    const Spacer(),
                    const Icon(Icons.chevron_right),
                  ]),
                ),
                const SizedBox(height: 22),
                Text(_post!.body, style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 16),
                Wrap(spacing: 8, children: _post!.tags.map((t) => Chip(label: Text('#$t'))).toList()),
                const Divider(height: 36),
                Text('Comments (${_comments.length})', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                if (_comments.isEmpty) const Text('No comments yet.'),
                ..._comments.map((comment) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                  title: Text('@${comment.username}'),
                  subtitle: Text(comment.body),
                )),
              ]),
  );
}
