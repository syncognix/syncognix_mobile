import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'syncognix_api_client.dart';

class AppServices {
  AppServices._();
  static final AppServices instance = AppServices._();

  final LocalAuthentication localAuth = LocalAuthentication();
  final SyncognixApiClient api = SyncognixApiClient();

  bool _initialized = false;
  Future<void>? _initFuture;
  bool get isReady => _initialized;

  Future<void> initialize() {
    return _initFuture ??= _doInitialize();
  }

  Future<void> _doInitialize() async {
    await api.loadSession();
    _initialized = true;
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

  // Keep verified App Links from reopening the same screen.
  Future<bool> openWebPage(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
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
        debugPrint('[Syncognix] Unable to launch ${uri.scheme} link');
      }
      return false;
    }
  }

  /// Converts low-level network/backend exceptions into clear user-facing copy.
  static String friendlyErrorMessage(
    Object error, {
    String fallback =
        'Something went wrong. Please check your connection and try again.',
  }) {
    if (error is TimeoutException) {
      return 'The request timed out. Please check your internet connection and try again.';
    }
    if (error is ApiException) {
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
    return fallback;
  }

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );

  static bool isValidEmail(String value) => _emailRegex.hasMatch(value.trim());
}
