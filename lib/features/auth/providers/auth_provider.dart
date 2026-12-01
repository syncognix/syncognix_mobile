import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/app_services.dart';

class AuthStateData {
  final User? user;
  final bool loading;
  final String? error;
  final bool biometricEnabled;

  const AuthStateData({
    this.user,
    this.loading = false,
    this.error,
    this.biometricEnabled = false,
  });

  bool get isAuthenticated => user != null;

  AuthStateData copyWith({
    User? user,
    bool clearUser = false,
    bool? loading,
    String? error,
    bool clearError = false,
    bool? biometricEnabled,
  }) {
    return AuthStateData(
      user: clearUser ? null : (user ?? this.user),
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthStateData> {
  StreamSubscription<AuthState>? _sub;

  AuthNotifier() : super(const AuthStateData()) {
    _init();
  }

  Future<void> _init() async {
    final bio = await AppServices.instance.secureStorage.read(key: 'biometric_enabled');
    final client = AppServices.instance.supabase;
    if (client != null) {
      state = state.copyWith(
        user: client.auth.currentUser,
        biometricEnabled: bio == 'true',
      );
      _sub = client.auth.onAuthStateChange.listen((data) {
        state = state.copyWith(
          user: data.session?.user,
          clearUser: data.session?.user == null,
        );
      });
    } else {
      state = state.copyWith(biometricEnabled: bio == 'true');
    }
  }

  Future<String?> signInWithPassword(String email, String password) async {
    final client = AppServices.instance.supabase;
    if (client == null) {
      return 'Supabase is not configured. Run with --dart-define=SUPABASE_URL and --dart-define=SUPABASE_ANON_KEY.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      final res = await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      state = state.copyWith(user: res.user, loading: false);
      return null;
    } on AuthException catch (e) {
      state = state.copyWith(loading: false, error: e.message);
      return e.message;
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
      return 'Unable to sign in. Please check your connection and try again.';
    }
  }

  Future<String?> sendMagicLink(String email) async {
    final client = AppServices.instance.supabase;
    if (client == null) {
      return 'Supabase is not configured. Run with --dart-define=SUPABASE_URL and --dart-define=SUPABASE_ANON_KEY.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      await client.auth.signInWithOtp(
        email: email.trim(),
        shouldCreateUser: false,
        emailRedirectTo: '${AppConfig.deepLinkScheme}://login-callback',
      );
      state = state.copyWith(loading: false);
      return null;
    } on AuthException catch (e) {
      state = state.copyWith(loading: false, error: e.message);
      return e.message;
    } catch (_) {
      state = state.copyWith(loading: false);
      return 'Unable to send sign-in link right now.';
    }
  }

  Future<String?> signUp({
    required String firstName,
    required String lastName,
    required String company,
    required String email,
    required String password,
  }) async {
    final client = AppServices.instance.supabase;
    if (client == null) {
      return 'Supabase is not configured. Run with --dart-define=SUPABASE_URL and --dart-define=SUPABASE_ANON_KEY.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      final res = await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'first_name': firstName.trim(),
          'last_name': lastName.trim(),
          'company_name': company.trim(),
        },
        emailRedirectTo: '${AppConfig.deepLinkScheme}://login-callback',
      );
      state = state.copyWith(user: res.user, loading: false);
      return null;
    } on AuthException catch (e) {
      state = state.copyWith(loading: false, error: e.message);
      return e.message;
    } catch (_) {
      state = state.copyWith(loading: false);
      return 'Unable to create account right now.';
    }
  }

  Future<String?> resetPassword(String email) async {
    final client = AppServices.instance.supabase;
    if (client == null) {
      return 'Supabase is not configured. Run with --dart-define=SUPABASE_URL and --dart-define=SUPABASE_ANON_KEY.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      await client.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: '${AppConfig.deepLinkScheme}://reset-callback',
      );
      state = state.copyWith(loading: false);
      return null;
    } on AuthException catch (e) {
      state = state.copyWith(loading: false, error: e.message);
      return e.message;
    } catch (_) {
      state = state.copyWith(loading: false);
      return 'Unable to send reset email right now.';
    }
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await AppServices.instance.secureStorage.write(
      key: 'biometric_enabled',
      value: enabled ? 'true' : 'false',
    );
    state = state.copyWith(biometricEnabled: enabled);
  }

  Future<void> signOut() async {
    final client = AppServices.instance.supabase;
    if (client != null) {
      await client.auth.signOut();
    }
    state = state.copyWith(clearUser: true, clearError: true);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthStateData>((ref) {
  return AuthNotifier();
});
