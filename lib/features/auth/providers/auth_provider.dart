import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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
    await AppServices.instance.initialize();
    final prefs = await SharedPreferences.getInstance();
    final bioEnabled = prefs.getBool('biometric_enabled') ?? false;
    final client = AppServices.instance.supabase;
    if (client != null) {
      state = state.copyWith(
        user: client.auth.currentUser,
        biometricEnabled: bioEnabled,
      );
      _sub = client.auth.onAuthStateChange.listen((data) {
        state = state.copyWith(
          user: data.session?.user,
          clearUser: data.session?.user == null,
        );
      });
    } else {
      state = state.copyWith(biometricEnabled: bioEnabled);
    }
  }

  String _friendlyAuthError(AuthException e) {
    final msg = e.message;
    if (msg.toLowerCase().contains('error sending confirmation email') ||
        msg.toLowerCase().contains('error sending magic link') ||
        msg.toLowerCase().contains('error sending recovery email')) {
      return 'Supabase could not send the verification email. Check your SMTP settings or disable "Confirm email" in Supabase Dashboard → Authentication → Providers → Email.';
    }
    if (msg.toLowerCase().contains('invalid login credentials')) {
      return 'Incorrect email or password. Please check your credentials and try again.';
    }
    if (msg.toLowerCase().contains('email not confirmed')) {
      return 'Please confirm your email address before signing in.';
    }
    if (msg.toLowerCase().contains('user already registered')) {
      return 'An account with this email already exists. Try signing in instead.';
    }
    return msg;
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
      final msg = _friendlyAuthError(e);
      state = state.copyWith(loading: false, error: msg);
      return msg;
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
      );
      state = state.copyWith(loading: false);
      return null;
    } on AuthException catch (e) {
      final msg = _friendlyAuthError(e);
      state = state.copyWith(loading: false, error: msg);
      return msg;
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
      );
      state = state.copyWith(user: res.user, loading: false);
      return null;
    } on AuthException catch (e) {
      final msg = _friendlyAuthError(e);
      state = state.copyWith(loading: false, error: msg);
      return msg;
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
      await client.auth.resetPasswordForEmail(email.trim());
      state = state.copyWith(loading: false);
      return null;
    } on AuthException catch (e) {
      final msg = _friendlyAuthError(e);
      state = state.copyWith(loading: false, error: msg);
      return msg;
    } catch (_) {
      state = state.copyWith(loading: false);
      return 'Unable to send reset email right now.';
    }
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', enabled);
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
