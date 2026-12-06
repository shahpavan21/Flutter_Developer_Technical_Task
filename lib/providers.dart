import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'data/models/user.dart';
import 'data/repositories/pulse_repository.dart';

final tokenStorageProvider = Provider((ref) => TokenStorage(const FlutterSecureStorage()));
final apiClientProvider = Provider((ref) => ApiClient(ref.watch(tokenStorageProvider)));
final repositoryProvider = Provider((ref) =>
    PulseRepository(ref.watch(apiClientProvider), ref.watch(tokenStorageProvider)));

class AuthState {
  const AuthState({this.user, this.loading = true, this.error});
  final User? user;
  final bool loading;
  final String? error;
  bool get signedIn => user != null;
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this.repository) : super(const AuthState()) {
    restoreSession();
  }
  final PulseRepository repository;

  Future<void> restoreSession() async {
    try {
      final token = await repository.storage.readAccessToken();
      if (token == null || token.isEmpty) {
        state = const AuthState(loading: false);
        return;
      }
      final user = await repository.currentUser();
      state = AuthState(user: user, loading: false);
    } catch (_) {
      await repository.logout();
      state = const AuthState(loading: false);
    }
  }

  Future<bool> signIn(String username, String password) async {
    state = const AuthState(loading: true);
    try {
      await repository.login(username, password);
      final user = await repository.currentUser();
      state = AuthState(user: user, loading: false);
      return true;
    } catch (error) {
      state = AuthState(loading: false, error: repository.errorMessage(error));
      return false;
    }
  }

  Future<void> signOut() async {
    await repository.logout();
    state = const AuthState(loading: false);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref.watch(repositoryProvider)),
);
