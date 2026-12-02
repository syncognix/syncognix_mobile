import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';

class AppServices {
  AppServices._();
  static final AppServices instance = AppServices._();

  final FlutterSecureStorage secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  final LocalAuthentication localAuth = LocalAuthentication();
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.siteBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {
        'Accept': 'application/json; charset=utf-8',
        'Accept-Charset': 'utf-8',
        'Content-Type': 'application/json; charset=utf-8',
      },
    ),
  );

  bool _supabaseReady = false;
  bool get isSupabaseReady => _supabaseReady;

  SupabaseClient? get supabase =>
      _supabaseReady ? Supabase.instance.client : null;

  Future<void> initialize() async {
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
