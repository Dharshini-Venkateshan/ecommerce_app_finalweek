
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/datasources/auth_datasource.dart';
import '../../data/models/user_model.dart';

// ─── AuthDataSource provider ──────────────────────────────────────────────────
final authDataSourceProvider = Provider<AuthDataSource>((ref) {
  return AuthDataSource();
});

// ─── Main auth provider ───────────────────────────────────────────────────────
final currentUserProvider =
    AsyncNotifierProvider<CurrentUserNotifier, UserModel?>(() {
  return CurrentUserNotifier();
});

class CurrentUserNotifier extends AsyncNotifier<UserModel?> {
  late final AuthDataSource _authDataSource;
  StreamSubscription<AuthState>? _subscription;

  @override
  Future<UserModel?> build() async {
    _authDataSource = ref.read(authDataSourceProvider);
    ref.onDispose(() => _subscription?.cancel());

    // ── Setup stream listener AFTER build completes ───────────────────────
    // Use microtask to delay the subscription until the event loop is clear.
    // This prevents trying to access Supabase.instance.client.auth before
    // it's fully initialized.
    Future.microtask(() => _setupListener());

    // ── Cold start: check for an existing cached session ──────────────────
    try {
      final currentUser = _authDataSource.getCurrentUser();
      if (currentUser == null) {
        return null;
      }
      return await _authDataSource.getProfile(currentUser.id);
    } catch (e) {
      // If getCurrentUser fails (e.g., client not ready), return null
      // and let the listener handle it once ready
      return null;
    }
  }

  void _setupListener() {
    _subscription = _authDataSource.authStateChanges.listen((authState) {
      switch (authState.event) {
        case AuthChangeEvent.signedIn:
        case AuthChangeEvent.userUpdated:
          _refreshUser();
          break;

        case AuthChangeEvent.signedOut:
          state = const AsyncValue.data(null);
          break;

        case AuthChangeEvent.tokenRefreshed:
          // Token silently renewed — no action needed.
          break;

        case AuthChangeEvent.initialSession:
          if (authState.session != null) {
            _refreshUser();
          } else {
            state = const AsyncValue.data(null);
          }
          break;

        case AuthChangeEvent.passwordRecovery:
          break;

        // ignore: deprecated_member_use
        case AuthChangeEvent.userDeleted:
          state = const AsyncValue.data(null);
          break;

        case AuthChangeEvent.mfaChallengeVerified:
          _refreshUser();
          break;
      }
    });
  }

  // ── Sign Up ───────────────────────────────────────────────────────────────
  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    String role = 'customer',
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = await _authDataSource.signUp(
        email: email,
        password: password,
        fullName: fullName,
        role: role,
      );
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  // ── Sign In ───────────────────────────────────────────────────────────────
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = await _authDataSource.signIn(
        email: email,
        password: password,
      );
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  // ── Sign Out ──────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    try {
      await _authDataSource.signOut();
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  // ── Update Profile ────────────────────────────────────────────────────────
  Future<void> updateProfile({String? fullName}) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    try {
      final updatedUser = await _authDataSource.updateProfile(
        userId: currentUser.id,
        fullName: fullName,
      );
      state = AsyncValue.data(updatedUser);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  // ── Private helpers ───────────────────────────────────────────────────────
  Future<void> _refreshUser() async {
    try {
      final supabaseUser = _authDataSource.getCurrentUser();
      if (supabaseUser == null) {
        state = const AsyncValue.data(null);
        return;
      }
      final profile = await _authDataSource.getProfile(supabaseUser.id);
      state = AsyncValue.data(profile);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

// ─── Convenience providers ────────────────────────────────────────────────────
final isAdminProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider).value;
  return user?.role == 'admin';
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider).value;
  return user != null;
});