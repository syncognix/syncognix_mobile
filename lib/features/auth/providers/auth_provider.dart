import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/app_services.dart';

class AuthStateData {
  final User? user;
  final bool loading;
  final String? error;
  final bool biometricEnabled;
  final bool pendingPasswordRecovery;

  const AuthStateData({
    this.user,
    this.loading = false,
    this.error,
    this.biometricEnabled = false,
    this.pendingPasswordRecovery = false,
  });

  bool get isAuthenticated => user != null;

  AuthStateData copyWith({
    User? user,
    bool clearUser = false,
    bool? loading,
    String? error,
    bool clearError = false,
    bool? biometricEnabled,
    bool? pendingPasswordRecovery,
  }) {
    return AuthStateData(
      user: clearUser ? null : (user ?? this.user),
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      pendingPasswordRecovery:
          pendingPasswordRecovery ?? this.pendingPasswordRecovery,
    );
  }
}

class AccountDeletionResult {
  final bool success;
  final bool deletedImmediately;
  final String message;

  const AccountDeletionResult({
    required this.success,
    required this.deletedImmediately,
    required this.message,
  });
}

class AuthNotifier extends StateNotifier<AuthStateData> {
  StreamSubscription<AuthState>? _sub;

  static const String _serviceUnavailableMsg =
      'Client portal service is temporarily unavailable. Please try again shortly or contact ${AppConfig.supportEmail}.';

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
        final isRecovery = data.event == AuthChangeEvent.passwordRecovery;
        state = state.copyWith(
          user: data.session?.user,
          clearUser: data.session?.user == null,
          pendingPasswordRecovery:
              isRecovery ? true : (data.session?.user == null ? false : null),
        );
      });
    } else {
      state = state.copyWith(biometricEnabled: bioEnabled);
    }
  }

  String _friendlyAuthError(AuthException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('error sending confirmation email') ||
        msg.contains('error sending magic link') ||
        msg.contains('error sending recovery email')) {
      return 'We could not send the email right now. Please try again in a few minutes or contact ${AppConfig.supportEmail}.';
    }
    if (msg.contains('invalid login credentials')) {
      return 'Incorrect email or password. Please check your credentials and try again.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Please confirm your email address using the link we sent before signing in.';
    }
    if (msg.contains('user already registered')) {
      return 'An account with this email already exists. Try signing in instead.';
    }
    if (msg.contains('rate limit') || msg.contains('too many requests')) {
      return 'Too many attempts. Please wait a moment before trying again.';
    }
    if (msg.contains('same password') || msg.contains('different from the old')) {
      return 'Please choose a new password that is different from your current password.';
    }
    return e.message;
  }

  Future<String?> signInWithPassword(String email, String password) async {
    final client = AppServices.instance.supabase;
    if (client == null) return _serviceUnavailableMsg;
    if (!AppServices.isValidEmail(email)) {
      return 'Please enter a valid email address.';
    }
    if (password.isEmpty) {
      return 'Please enter your password.';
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
      final msg = AppServices.friendlyErrorMessage(
        e,
        fallback: 'Unable to sign in. Please check your connection and try again.',
      );
      state = state.copyWith(loading: false, error: msg);
      return msg;
    }
  }

  Future<String?> sendMagicLink(String email) async {
    final client = AppServices.instance.supabase;
    if (client == null) return _serviceUnavailableMsg;
    if (!AppServices.isValidEmail(email)) {
      return 'Please enter a valid account email address.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      await client.auth.signInWithOtp(
        email: email.trim(),
        shouldCreateUser: false,
        emailRedirectTo: kIsWeb ? null : AppConfig.authCallbackUrl,
      );
      state = state.copyWith(loading: false);
      return null;
    } on AuthException catch (e) {
      final msg = _friendlyAuthError(e);
      state = state.copyWith(loading: false, error: msg);
      return msg;
    } catch (e) {
      final msg = AppServices.friendlyErrorMessage(
        e,
        fallback: 'Unable to send sign-in link right now. Please try again.',
      );
      state = state.copyWith(loading: false, error: msg);
      return msg;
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
    if (client == null) return _serviceUnavailableMsg;
    if (!AppServices.isValidEmail(email)) {
      return 'Please enter a valid work email address.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      final res = await client.auth.signUp(
        email: email.trim(),
        password: password,
        emailRedirectTo: kIsWeb ? null : AppConfig.authCallbackUrl,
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
    } catch (e) {
      final msg = AppServices.friendlyErrorMessage(
        e,
        fallback: 'Unable to create your account right now. Please try again.',
      );
      state = state.copyWith(loading: false, error: msg);
      return msg;
    }
  }

  Future<String?> resetPassword(String email) async {
    final client = AppServices.instance.supabase;
    if (client == null) return _serviceUnavailableMsg;
    if (!AppServices.isValidEmail(email)) {
      return 'Please enter a valid account email address.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      await client.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: kIsWeb ? null : AppConfig.authCallbackUrl,
      );
      state = state.copyWith(loading: false);
      return null;
    } on AuthException catch (e) {
      final msg = _friendlyAuthError(e);
      state = state.copyWith(loading: false, error: msg);
      return msg;
    } catch (e) {
      final msg = AppServices.friendlyErrorMessage(
        e,
        fallback: 'Unable to send reset email right now. Please try again.',
      );
      state = state.copyWith(loading: false, error: msg);
      return msg;
    }
  }

  Future<String?> updatePassword(String newPassword) async {
    final client = AppServices.instance.supabase;
    if (client == null || client.auth.currentUser == null) {
      return 'Please sign in or open your recovery link before setting a new password.';
    }
    if (newPassword.length < 8) {
      return 'Password must be at least 8 characters long.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      final res = await client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      state = state.copyWith(
        user: res.user ?? state.user,
        loading: false,
        pendingPasswordRecovery: false,
      );
      return null;
    } on AuthException catch (e) {
      final msg = _friendlyAuthError(e);
      state = state.copyWith(loading: false, error: msg);
      return msg;
    } catch (e) {
      final msg = AppServices.friendlyErrorMessage(
        e,
        fallback: 'Unable to update password right now. Please try again.',
      );
      state = state.copyWith(loading: false, error: msg);
      return msg;
    }
  }

  /// Permanently deletes the signed-in user's account via the `delete_own_account`
  /// Supabase RPC when deployed, or records an authenticated high-priority account
  /// deletion request in `support_tickets` and signs the user out cleanly.
  Future<AccountDeletionResult> deleteAccount() async {
    final client = AppServices.instance.supabase;
    final user = client?.auth.currentUser;
    if (client == null || user == null) {
      return const AccountDeletionResult(
        success: false,
        deletedImmediately: false,
        message: 'You must be signed in to delete your account.',
      );
    }

    state = state.copyWith(loading: true, clearError: true);
    try {
      await client.rpc('delete_own_account');
      await _clearLocalSessionPreferences();
      try {
        await client.auth.signOut();
      } catch (_) {}
      state = state.copyWith(
        clearUser: true,
        clearError: true,
        loading: false,
        biometricEnabled: false,
        pendingPasswordRecovery: false,
      );
      return const AccountDeletionResult(
        success: true,
        deletedImmediately: true,
        message: 'Your Syncognix account and associated portal data have been permanently deleted.',
      );
    } catch (_) {
      // Fallback: submit an authenticated deletion request ticket so the request
      // is recorded and honored even before the SQL RPC is deployed on Supabase.
      try {
        final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
        await client.from('support_tickets').insert({
          'user_id': user.id,
          'subject': 'Account Deletion Request',
          'message':
              'User (${user.email ?? user.id}) requested permanent deletion of their Syncognix Client Portal account and associated personal data from the Syncognix app ($platform).',
          'priority': 'high',
          'status': 'open',
        });
        await _clearLocalSessionPreferences();
        await client.auth.signOut();
        state = state.copyWith(
          clearUser: true,
          clearError: true,
          loading: false,
          biometricEnabled: false,
          pendingPasswordRecovery: false,
        );
        return const AccountDeletionResult(
          success: true,
          deletedImmediately: false,
          message:
              'Your account deletion request has been submitted and you have been signed out. Our team will complete permanent deletion and confirm by email.',
        );
      } catch (e) {
        final msg = AppServices.friendlyErrorMessage(
          e,
          fallback:
              'Could not submit your account deletion request right now. Please try again or email ${AppConfig.supportEmail}.',
        );
        state = state.copyWith(loading: false, error: msg);
        return AccountDeletionResult(
          success: false,
          deletedImmediately: false,
          message: msg,
        );
      }
    }
  }

  Future<void> _clearLocalSessionPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('biometric_enabled');
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', enabled);
    state = state.copyWith(biometricEnabled: enabled);
  }

  Future<void> signOut() async {
    final client = AppServices.instance.supabase;
    if (client != null) {
      try {
        await client.auth.signOut();
      } catch (_) {}
    }
    state = state.copyWith(
      clearUser: true,
      clearError: true,
      pendingPasswordRecovery: false,
    );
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
