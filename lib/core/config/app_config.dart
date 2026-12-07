/// Runtime configuration for Syncognix Web, Android & iOS.
///
/// Connects securely over HTTPS to Syncognix's Next.js + Hostinger MySQL API
/// (`https://syncognix.com/api/mobile/*`). Can be overridden at build time via
/// `--dart-define=SITE_BASE_URL=...` or `--dart-define=API_BASE_URL=...`.
///
/// SECURITY: Database credentials never exist in the mobile app. All MySQL
/// queries run strictly on the server behind Better Auth Bearer tokens.
class AppConfig {
  const AppConfig._();

  static const String siteBaseUrl = String.fromEnvironment(
    'SITE_BASE_URL',
    defaultValue: 'https://syncognix.com',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '$siteBaseUrl/api/mobile',
  );

  static const String syncPulseApiUrl = '$siteBaseUrl/api/syncpulse';

  static const String deepLinkScheme = 'syncognix';
  static const String deepLinkHost = 'syncognix.com';
  static const String authCallbackUrl = '$deepLinkScheme://login-callback/';

  static bool get isBackendConfigured => apiBaseUrl.trim().isNotEmpty;

  static const String privacyPolicyUrl = '$siteBaseUrl/privacy';
  static const String termsOfServiceUrl = '$siteBaseUrl/terms';

  static const String contactEmail = 'contact@syncognix.com';
  static const String supportEmail = 'support@syncognix.com';
  static const String helpEmail = 'help@syncognix.com';
  static const String phoneNumber = '+1 (307) 445-3735';
  static const String phoneDial = '+13074453735';
}
