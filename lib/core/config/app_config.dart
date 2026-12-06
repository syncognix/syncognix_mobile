/// Runtime configuration for Syncognix Web, Android & iOS.
///
/// Uses the public Supabase URL and Publishable Key (protected by Row Level
/// Security). Can still be overridden at build time via `--dart-define`.
///
/// SECURITY: Never embed a Supabase `service_role` or `sb_secret_` key here.
class AppConfig {
  const AppConfig._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://gedmamhxqbwiauisqtjk.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_TJgotowPxD90TuPmzzWO9g_uCMc99W8',
  );
  static const String siteBaseUrl = String.fromEnvironment(
    'SITE_BASE_URL',
    defaultValue: 'https://syncognix.com',
  );
  static const String deepLinkScheme = 'syncognix';
  static const String deepLinkHost = 'syncognix.com';
  static const String authCallbackUrl = '$deepLinkScheme://login-callback/';

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static const String privacyPolicyUrl = '$siteBaseUrl/privacy';
  static const String termsOfServiceUrl = '$siteBaseUrl/terms';

  static const String contactEmail = 'contact@syncognix.com';
  static const String supportEmail = 'support@syncognix.com';
  static const String helpEmail = 'help@syncognix.com';
  static const String phoneNumber = '+1 (307) 445-3735';
  static const String phoneDial = '+13074453735';
}
