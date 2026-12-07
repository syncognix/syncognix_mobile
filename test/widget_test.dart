import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncognix_mobile/core/services/app_services.dart';
import 'package:syncognix_mobile/core/services/google_play_billing_service.dart';
import 'package:syncognix_mobile/core/widgets/liquid_glass_nav_bar.dart';
import 'package:syncognix_mobile/core/widgets/liquid_sync_hero.dart';
import 'package:syncognix_mobile/core/widgets/syncognix_widgets.dart';
import 'package:syncognix_mobile/features/services/data/services_repository.dart';
import 'package:syncognix_mobile/features/services/models/service_models.dart';
import 'package:syncognix_mobile/main.dart';

void main() {
  late ServicesCatalog loadedCatalog;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    loadedCatalog = await ServicesRepository().loadCatalog();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    AppServices.instance.supabase?.auth.stopAutoRefresh();
  });

  test('Services catalog loads all 11 categories and 146 services cleanly', () {
    expect(loadedCatalog.categories.length, 11);
    expect(loadedCatalog.services.length, 146);

    // Ensure zero UTF-8 mojibake in the entire 146-service catalog
    for (final s in loadedCatalog.services) {
      expect(s.title.contains('â€'), isFalse);
      expect(s.description.contains('â€'), isFalse);
      expect(s.title.contains('Â·'), isFalse);
    }
  });

  test('Email validation and network error formatting work reliably', () {
    expect(AppServices.isValidEmail('client@syncognix.com'), isTrue);
    expect(AppServices.isValidEmail('bad-email'), isFalse);
    expect(AppServices.isValidEmail('user@domain'), isFalse);
    expect(
      AppServices.friendlyErrorMessage(TimeoutException('timeout')),
      contains('timed out'),
    );
    expect(
      AppServices.friendlyErrorMessage(
          Exception('SocketException: Failed host lookup')),
      contains('No internet connection'),
    );
  });

  test('Google Play Billing SKU builder generates valid Play Console IDs', () {
    final sku = PlayPurchaseItem.buildProductId(
      'syncognix_svc',
      'web-app-development',
      'Growth Pro',
    );
    expect(sku.length, lessThanOrEqualTo(40));
    expect(RegExp(r'^[a-z0-9_]+$').hasMatch(sku), isTrue);
    expect(sku.startsWith('syncognix_svc_'), isTrue);
  });

  testWidgets(
      'Syncognix V1.5 splash transitions to home, navigates tabs, and toggles theme',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          servicesCatalogProvider.overrideWith((ref) async => loadedCatalog),
        ],
        child: const SyncognixApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // V1.5 Splash renders pure S-Mark & Wordmark choreography (no clutter)
    expect(find.byType(SyncognixMark), findsOneWidget);
    expect(find.byType(SyncognixWordmark), findsOneWidget);

    // Advance past splash bootstrap & transition
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(LiquidSyncHero), findsOneWidget);
    expect(find.byType(LiquidGlassNavBar), findsOneWidget);
    expect(find.textContaining('Your next move.'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);

    // Toggle theme from Dark -> Light -> Dark
    final toggleFinder = find.byIcon(Icons.light_mode_outlined);
    expect(toggleFinder, findsOneWidget);
    await tester.tap(toggleFinder);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);

    // Navigate across all bottom navigation tabs
    await tester.tap(find.text('Services'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Services & Pricing'), findsOneWidget);
    expect(find.text('146 services · 11 disciplines'), findsOneWidget);

    await tester.tap(find.text('Projects'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Projects & Portal'), findsOneWidget);

    await tester.tap(find.text('Support'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Client Support'), findsOneWidget);

    await tester.tap(find.text('Account'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Account & Settings'), findsOneWidget);

    expect(tester.takeException(), isNull);
    AppServices.instance.supabase?.auth.stopAutoRefresh();
  });

  testWidgets('Home layout renders without overflow on compact Android 10 screen',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          servicesCatalogProvider.overrideWith((ref) async => loadedCatalog),
        ],
        child: const MediaQuery(
          data: MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.25),
          ),
          child: SyncognixApp(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(LiquidSyncHero), findsOneWidget);
    expect(find.byType(LiquidGlassNavBar), findsOneWidget);
    expect(find.textContaining('Your next move.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    AppServices.instance.supabase?.auth.stopAutoRefresh();
  });

  testWidgets('Wide tablet layout renders top navigation bar without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          servicesCatalogProvider.overrideWith((ref) async => loadedCatalog),
        ],
        child: const SyncognixApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Services (146)'), findsOneWidget);
    expect(tester.takeException(), isNull);
    AppServices.instance.supabase?.auth.stopAutoRefresh();
  });
}
