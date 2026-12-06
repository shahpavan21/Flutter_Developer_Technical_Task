import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pulse/features/auth/splash_screen.dart';
import '../../providers.dart';
import '../../features/auth/login_screen.dart';
import '../../features/feed/feed_screen.dart';
import '../../features/post_detail/post_detail_screen.dart';
import '../../features/create_post/create_post_screen.dart';
import '../../features/profile/profile_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);
  return GoRouter(
    initialLocation: '/feed',

    redirect: (context, state) {
      // Wait until saved authentication is checked.
      if (auth.loading) {
        return null;
      }

      final onLogin = state.matchedLocation == '/login';

      // Not logged in: show login.
      if (!auth.signedIn && !onLogin) {
        return '/login';
      }

      // Logged in: don't allow the login screen.
      if (auth.signedIn && onLogin) {
        return '/feed';
      }

      return null;
    },

    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/feed',
        builder: (context, state) => const FeedScreen(),
      ),
      GoRoute(
        path: '/post/:id',
        builder: (context, state) => PostDetailScreen(
          postId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/create',
        builder: (context, state) => const CreatePostScreen(),
      ),
      GoRoute(
        path: '/profile/:id',
        builder: (context, state) => ProfileScreen(
          userId: int.parse(state.pathParameters['id']!),
        ),
      ),
    ],
  );
});
