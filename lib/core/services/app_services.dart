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
    } else {
      debugPrint(
        '[Syncognix] Running without Supabase credentials. '
        'Provide --dart-define=SUPABASE_URL and --dart-define=SUPABASE_ANON_KEY to enable live auth & portal data.',
      );
    }
  }

  Future<bool> canUseBiometrics() async {
    try {
      final supported = await localAuth.isDeviceSupported();
      final canCheck = await localAuth.canCheckBiometrics;
      return supported && canCheck;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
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

  Future<bool> openExternalUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
