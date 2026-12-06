import 'package:flutter/material.dart';
import '../../data/models/post.dart';

class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post, required this.onTap});
  final Post post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(post.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(post.body, maxLines: 2, overflow: TextOverflow.ellipsis),
            if (post.tags.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(spacing: 6, runSpacing: 6, children: post.tags.map((tag) => Chip(
                label: Text('#$tag', style: const TextStyle(fontSize: 11)),
                visualDensity: VisualDensity.compact,
                side: BorderSide.none,
                backgroundColor: colors.secondaryContainer,
              )).toList()),
            ],
            const SizedBox(height: 10),
            Row(children: [
              Icon(Icons.favorite_border, size: 17, color: colors.primary),
              const SizedBox(width: 5),
              Text('${post.likes}'),
              const SizedBox(width: 18),
              const Icon(Icons.visibility_outlined, size: 17),
              const SizedBox(width: 5),
              Text('${post.views}'),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios, size: 14),
            ]),
          ]),
        ),
      ),
    );
  }
}
