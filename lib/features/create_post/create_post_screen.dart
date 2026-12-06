import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});
  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    setState(() { _submitting = true; _error = null; });
    try {
      final userId = ref.read(authControllerProvider).user!.id;
      await ref.read(repositoryProvider).createPost(
        title: _title.text.trim(), body: _body.text.trim(), userId: userId);
      if (mounted) context.go('/feed');
    } catch (e) {
      if (mounted) setState(() => _error = ref.read(repositoryProvider).errorMessage(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Create post')),
    body: SafeArea(child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Share something with the community.', style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 20),
        TextFormField(
          controller: _title,
          maxLength: 120,
          decoration: const InputDecoration(labelText: 'Title', hintText: 'Give your post a title'),
          validator: (v) {
            final value = v?.trim() ?? '';
            if (value.isEmpty) return 'Title is required';
            if (value.length < 5) return 'Title must be at least 5 characters';
            if (value.length > 120) return 'Title must be at most 120 characters';
            return null;
          },
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _body,
          minLines: 7,
          maxLines: 12,
          maxLength: 2000,
          decoration: const InputDecoration(labelText: 'What is on your mind?', alignLabelWithHint: true),
          validator: (v) => (v?.trim().length ?? 0) < 20 ? 'Body must be at least 20 characters' : null,
        ),
        if (_error != null) Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting ? const SizedBox(height: 20, width: 20,
            child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Publish post'),
        ),
      ])),
    )),
  );
}
