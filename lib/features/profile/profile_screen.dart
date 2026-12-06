import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/post.dart';
import '../../data/models/user.dart';
import '../../providers.dart';
import '../../shared/widgets/avatar.dart';
import '../../shared/widgets/post_card.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, required this.userId});
  final int userId;
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  User? _user;
  List<Post> _posts = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(repositoryProvider);
      final result = await Future.wait([repo.getUser(widget.userId), repo.getUserPosts(widget.userId)]);
      if (!mounted) return;
      setState(() { _user = result[0] as User; _posts = result[1] as List<Post>; });
    } catch (e) {
      if (mounted) setState(() => _error = ref.read(repositoryProvider).errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ownUser = ref.watch(authControllerProvider).user;
    final isOwnProfile = ownUser?.id == widget.userId;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile'), actions: [
        if (isOwnProfile) IconButton(
          tooltip: 'Logout',
          onPressed: () async {
            await ref.read(authControllerProvider.notifier).signOut();
            if (context.mounted) context.go('/login');
          },
          icon: const Icon(Icons.logout),
        ),
      ]),
      body: _loading ? const Center(child: CircularProgressIndicator())
          : _error != null ? Center(child: Text(_error!))
          : ListView(padding: const EdgeInsets.all(16), children: [
              Card(child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  UserAvatar(imageUrl: _user!.image, name: _user!.fullName, radius: 38),
                  const SizedBox(height: 12),
                  Text(_user!.fullName, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  Text('@${_user!.username}'),
                  if (_user!.email.isNotEmpty) Text(_user!.email),
                  const SizedBox(height: 8),
                  Text('${_posts.length} posts'),
                ]),
              )),
              const SizedBox(height: 20),
              Text('Posts', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (_posts.isEmpty) const Text('No posts to show.'),
              ..._posts.map((post) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PostCard(post: post, onTap: () => context.push('/post/${post.id}')),
              )),
            ]),
    );
  }
}
