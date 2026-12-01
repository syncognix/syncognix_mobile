class AppConfig {
  const AppConfig._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String siteBaseUrl = String.fromEnvironment(
    'SITE_BASE_URL',
    defaultValue: 'https://syncognix.com',
  );
  static const String deepLinkScheme = 'syncognix';
  static const String deepLinkHost = 'syncognix.com';

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static const String contactEmail = 'contact@syncognix.com';
  static const String supportEmail = 'support@syncognix.com';
  static const String helpEmail = 'help@syncognix.com';
  static const String phoneNumber = '+1 (307) 445-3735';
  static const String phoneDial = '+13074453735';
}
