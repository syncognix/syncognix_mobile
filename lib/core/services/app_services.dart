import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';

class AppServices {
  AppServices._();
  static final AppServices instance = AppServices._();

  final LocalAuthentication localAuth = LocalAuthentication();

  bool _supabaseReady = false;
  Future<void>? _initFuture;
  bool get isSupabaseReady => _supabaseReady;

  SupabaseClient? get supabase =>
      _supabaseReady ? Supabase.instance.client : null;

  Future<void> initialize() {
    return _initFuture ??= _doInitialize();
  }

  Future<void> _doInitialize() async {
    if (AppConfig.isSupabaseConfigured) {
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabaseAnonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      _supabaseReady = true;
    } else if (kDebugMode) {
      debugPrint(
        '[Syncognix] Running without Supabase credentials. '
        'Provide --dart-define=SUPABASE_URL and --dart-define=SUPABASE_ANON_KEY to enable live auth & portal data.',
      );
    }
  }

  Future<bool> canUseBiometrics() async {
    if (kIsWeb) return false;
    try {
      final supported = await localAuth.isDeviceSupported();
      if (!supported) return false;
      final canCheck = await localAuth.canCheckBiometrics;
      final available = await localAuth.getAvailableBiometrics();
      return canCheck || available.isNotEmpty || supported;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateWithBiometrics() async {
    if (kIsWeb) return false;
    try {
      final supported = await localAuth.isDeviceSupported();
      if (!supported) return false;
      return await localAuth.authenticate(
        localizedReason: 'Authenticate to access your Syncognix Client Portal',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  static const Set<String> _allowedSchemes = {'https', 'mailto', 'tel'};

  Future<bool> openExternalUrl(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !_allowedSchemes.contains(uri.scheme.toLowerCase())) {
      return false;
    }
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return true;
      if (uri.scheme.toLowerCase() == 'https') {
        return await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      }
      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Syncognix] Unable to launch $url: $e');
      }
      return false;
    }
  }

  /// Converts low-level network/backend exceptions into clear user-facing copy.
  static String friendlyErrorMessage(
    Object error, {
    String fallback = 'Something went wrong. Please check your connection and try again.',
  }) {
    if (error is TimeoutException) {
      return 'The request timed out. Please check your internet connection and try again.';
    }
    if (error is AuthException) {
      return error.message;
    }
    if (error is StateError) {
      return error.message;
    }
    final text = error.toString().toLowerCase();
    if (text.contains('socketexception') ||
        text.contains('failed host lookup') ||
        text.contains('network is unreachable') ||
        text.contains('connection refused') ||
        text.contains('clientexception')) {
      return 'No internet connection. Please reconnect and try again.';
    }
    if (error is PostgrestException) {
      if (error.code == '42501') {
        return 'You do not have permission to perform this action.';
      }
      return fallback;
    }
    return fallback;
  }

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );

  static bool isValidEmail(String value) => _emailRegex.hasMatch(value.trim());
}
