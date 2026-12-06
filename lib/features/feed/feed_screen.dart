import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/post.dart';
import '../../providers.dart';
import '../../shared/widgets/post_card.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});
  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  final List<Post> _posts = [];
  Timer? _debounce;
  bool _initialLoading = true, _loadingMore = false, _hasMore = true;
  String? _error;
  int _skip = 0, _searchGeneration = 0;
  bool _searching = false;
  static const _pageSize = 10;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_searching && _scroll.position.extentAfter < 350) _loadMore();
  }

  Future<void> _loadFirstPage() async {
    setState(() { _initialLoading = true; _error = null; _skip = 0; _hasMore = true; });
    try {
      final data = await ref.read(repositoryProvider).getPosts(skip: 0);
      if (!mounted) return;
      setState(() { _posts..clear()..addAll(data); _skip = data.length; _hasMore = data.length == _pageSize; });
    } catch (e) {
      if (mounted) setState(() => _error = ref.read(repositoryProvider).errorMessage(e));
    } finally {
      if (mounted) setState(() => _initialLoading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore || _initialLoading) return;
    setState(() => _loadingMore = true);
    try {
      final data = await ref.read(repositoryProvider).getPosts(skip: _skip);
      if (!mounted) return;
      setState(() {
        _posts.addAll(data);
        _skip += data.length;
        _hasMore = data.length == _pageSize;
      });
    } catch (e) {
      if (mounted) setState(() => _error = ref.read(repositoryProvider).errorMessage(e));
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _runSearch(value.trim()));
  }

  Future<void> _runSearch(String query) async {
    final generation = ++_searchGeneration;
    if (query.isEmpty) {
      setState(() { _searching = false; _error = null; });
      await _loadFirstPage();
      return;
    }
    setState(() { _searching = true; _initialLoading = true; _error = null; });
    try {
      final data = await ref.read(repositoryProvider).searchPosts(query);
      if (!mounted || generation != _searchGeneration) return;
      setState(() { _posts..clear()..addAll(data); _hasMore = false; });
    } catch (e) {
      if (mounted && generation == _searchGeneration) {
        setState(() => _error = ref.read(repositoryProvider).errorMessage(e));
      }
    } finally {
      if (mounted && generation == _searchGeneration) setState(() => _initialLoading = false);
    }
  }

  Future<void> _refresh() async {
    if (_search.text.isNotEmpty) {
      await _runSearch(_search.text.trim());
    } else {
      await _loadFirstPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pulse', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(tooltip: 'Profile', onPressed: () => context.push('/profile/${user?.id}'),
            icon: const Icon(Icons.account_circle_outlined)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/create'),
        child: const Icon(Icons.add),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: TextField(
            controller: _search,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search posts',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty ? null : IconButton(
                onPressed: () { _search.clear(); _onSearchChanged(''); setState(() {}); },
                icon: const Icon(Icons.close)),
            ),
          ),
        ),
        Expanded(child: _initialLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null && _posts.isEmpty
                ? _ErrorView(message: _error!, onRetry: _refresh)
                : RefreshIndicator(
                    onRefresh: _refresh,
                    child: _posts.isEmpty
                        ? ListView(children: const [SizedBox(height: 150), Center(child: Text('No posts found.'))])
                        : ListView.builder(
                            controller: _scroll,
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                            itemCount: _posts.length + 1,
                            itemBuilder: (context, index) {
                              if (index == _posts.length) {
                                if (_loadingMore) return const Padding(
                                  padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator()));
                                if (!_hasMore) return const Padding(
                                  padding: EdgeInsets.all(20), child: Center(child: Text('You are all caught up.')));
                                if (_error != null) return TextButton(onPressed: _loadMore, child: const Text('Retry loading posts'));
                                return const SizedBox(height: 20);
                              }
                              final post = _posts[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: PostCard(post: post, onTap: () => context.push('/post/${post.id}')),
                              );
                            },
                          ),
                  )),
      ]),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.cloud_off, size: 44),
      const SizedBox(height: 12),
      Text(message, textAlign: TextAlign.center),
      const SizedBox(height: 12),
      FilledButton(onPressed: onRetry, child: const Text('Retry')),
    ]),
  ));
}
