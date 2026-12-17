import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/app_services.dart';
import '../../../core/services/syncognix_api_client.dart';

class AuthStateData {
  final SyncognixUser? user;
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
    SyncognixUser? user,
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
  AuthNotifier() : super(const AuthStateData()) {
    _init();
  }

  SyncognixApiClient get _api => AppServices.instance.api;

  Future<void> _init() async {
    await AppServices.instance.initialize();
    final prefs = await SharedPreferences.getInstance();
    final bioEnabled = prefs.getBool('biometric_enabled') ?? false;
    final cached = _api.currentUser;
    if (!mounted) return;
    state = state.copyWith(
      user: cached,
      biometricEnabled: bioEnabled,
    );

    // Silently refresh session from Hostinger MySQL API if a token is stored
    final originalToken = _api.token;
    if (originalToken != null && originalToken.isNotEmpty) {
      try {
        final data = await _api.getJson('/auth/session');
        if (!mounted || _api.token != originalToken) return;
        final userMap = data['user'] as Map<String, dynamic>?;
        if (userMap != null) {
          final freshUser = SyncognixUser.fromMap(userMap);
          await _api.updateCachedUser(freshUser);
          if (!mounted || _api.token != originalToken) return;
          state = state.copyWith(user: freshUser);
        }
      } on ApiException catch (e) {
        if (e.statusCode == 401 && _api.token == originalToken) {
          await _api.clearSession();
          if (!mounted) return;
          await _clearLocalSessionPreferences();
          if (mounted) {
            state = state.copyWith(clearUser: true, biometricEnabled: false);
          }
        }
      } catch (_) {
        // Keep cached user when offline.
      }
    }
  }

  Future<String?> signInWithPassword(String email, String password) async {
    if (!AppServices.isValidEmail(email)) {
      return 'Please enter a valid email address.';
    }
    if (password.isEmpty) {
      return 'Please enter your password.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      final data = await _api.postJson(
        '/auth/login',
        {'email': email.trim(), 'password': password},
        auth: false,
      );
      final token = data['token']?.toString() ?? '';
      final userMap = data['user'] as Map<String, dynamic>?;
      if (token.isEmpty || userMap == null) {
        throw const ApiException(
          500,
          'Unexpected response from Syncognix server. Please try again.',
        );
      }
      final user = SyncognixUser.fromMap(userMap);
      await _api.saveSession(token, user);
      if (!mounted) return null;
      state = state.copyWith(user: user, loading: false);
      return null;
    } catch (e) {
      final msg = AppServices.friendlyErrorMessage(
        e,
        fallback:
            'Unable to sign in. Please check your credentials and try again.',
      );
      if (mounted) state = state.copyWith(loading: false, error: msg);
      return msg;
    }
  }

  Future<String?> sendMagicLink(String email) async {
    if (!AppServices.isValidEmail(email)) {
      return 'Please enter a valid account email address.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      await _api.postJson(
        '/auth/magic-link',
        {'email': email.trim()},
        auth: false,
      );
      if (mounted) state = state.copyWith(loading: false);
      return null;
    } catch (e) {
      final msg = AppServices.friendlyErrorMessage(
        e,
        fallback: 'Unable to send sign-in link right now. Please try again.',
      );
      if (mounted) state = state.copyWith(loading: false, error: msg);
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
    if (!AppServices.isValidEmail(email)) {
      return 'Please enter a valid work email address.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      await _api.postJson(
        '/auth/register',
        {
          'first_name': firstName.trim(),
          'last_name': lastName.trim(),
          'company_name': company.trim(),
          'email': email.trim(),
          'password': password,
        },
        auth: false,
      );
      if (mounted) state = state.copyWith(loading: false);
      return null;
    } catch (e) {
      final msg = AppServices.friendlyErrorMessage(
        e,
        fallback: 'Unable to create your account right now. Please try again.',
      );
      if (mounted) state = state.copyWith(loading: false, error: msg);
      return msg;
    }
  }

  Future<String?> resetPassword(String email) async {
    if (!AppServices.isValidEmail(email)) {
      return 'Please enter a valid account email address.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      await _api.postJson(
        '/auth/forgot-password',
        {'email': email.trim()},
        auth: false,
      );
      if (mounted) state = state.copyWith(loading: false);
      return null;
    } catch (e) {
      final msg = AppServices.friendlyErrorMessage(
        e,
        fallback: 'Unable to send reset email right now. Please try again.',
      );
      if (mounted) state = state.copyWith(loading: false, error: msg);
      return msg;
    }
  }

  Future<String?> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (!_api.isAuthenticated) {
      return 'Please sign in before changing your password.';
    }
    if (currentPassword.isEmpty) {
      return 'Please enter your current password.';
    }
    if (newPassword.length < 8) {
      return 'Password must be at least 8 characters long.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      await _api.postJson('/auth/password', {
        'current_password': currentPassword,
        'new_password': newPassword,
      });
      if (mounted) {
        state = state.copyWith(loading: false, pendingPasswordRecovery: false);
      }
      return null;
    } catch (e) {
      final msg = AppServices.friendlyErrorMessage(
        e,
        fallback: 'Unable to update password right now. Please try again.',
      );
      if (mounted) state = state.copyWith(loading: false, error: msg);
      return msg;
    }
  }

  void syncUser(SyncognixUser user) {
    state = state.copyWith(user: user);
  }

  /// Permanently deletes the signed-in user's account in Hostinger MySQL
  /// (Better Auth tables + profile retirement) via DELETE /api/mobile/auth/account.
  Future<AccountDeletionResult> deleteAccount() async {
    if (!_api.isAuthenticated) {
      return const AccountDeletionResult(
        success: false,
        deletedImmediately: false,
        message: 'You must be signed in to delete your account.',
      );
    }

    state = state.copyWith(loading: true, clearError: true);
    try {
      final res = await _api.deleteJson('/auth/account');
      await _clearLocalSessionPreferences();
      await _api.clearSession();
      if (mounted) {
        state = state.copyWith(
          clearUser: true,
          clearError: true,
          loading: false,
          biometricEnabled: false,
          pendingPasswordRecovery: false,
        );
      }
      return AccountDeletionResult(
        success: true,
        deletedImmediately: res['deletedImmediately'] == true,
        message: res['message']?.toString() ??
            'Your Syncognix account and associated portal data have been permanently deleted.',
      );
    } catch (e) {
      final msg = AppServices.friendlyErrorMessage(
        e,
        fallback:
            'Could not delete your account right now. Please try again or email ${AppConfig.supportEmail}.',
      );
      if (mounted) state = state.copyWith(loading: false, error: msg);
      return AccountDeletionResult(
        success: false,
        deletedImmediately: false,
        message: msg,
      );
    }
  }

  Future<void> _clearLocalSessionPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('biometric_enabled');
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', enabled);
    if (mounted) state = state.copyWith(biometricEnabled: enabled);
  }

  Future<void> signOut() async {
    // Capture the outgoing token in the request before clearing local state.
    final logout = _api.token == null
        ? null
        : _api.postJson('/auth/logout', const {}).then<void>((_) {},
            onError: (Object _) {});
    await _api.clearSession();
    await _clearLocalSessionPreferences();
    if (mounted) state = const AuthStateData();
    if (logout != null) unawaited(logout);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthStateData>((ref) {
  return AuthNotifier();
});
