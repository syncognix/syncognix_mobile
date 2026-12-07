import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncognix_mobile/core/services/app_services.dart';
import 'package:syncognix_mobile/core/services/google_play_billing_service.dart';
import 'package:syncognix_mobile/core/widgets/liquid_glass_nav_bar.dart';
import 'package:syncognix_mobile/core/widgets/syncognix_widgets.dart';
import 'package:syncognix_mobile/core/widgets/syncpulse_hero_card.dart';
import 'package:syncognix_mobile/features/services/data/services_repository.dart';
import 'package:syncognix_mobile/features/services/models/service_models.dart';
import 'package:syncognix_mobile/features/syncpulse/syncpulse_agent.dart';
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

  test('Services catalog loads cleanly with zero UTF-8 mojibake', () {
    expect(loadedCatalog.categories.length, 11);
    expect(loadedCatalog.services.length, 146);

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
      'Syncognix V1.5 transitions to SyncPulse Hero 3, opens Right-Side drawers, navigates Liquid Glass tabs, and toggles theme',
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

    // V1.5 Splash renders pure S-Mark & Wordmark choreography
    expect(find.byType(SyncognixMark), findsOneWidget);
    expect(find.byType(SyncognixWordmark), findsOneWidget);

    // Advance past splash bootstrap & transition
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(SyncPulseHeroCard), findsOneWidget);
    expect(find.byType(LiquidGlassNavBar), findsOneWidget);
    expect(find.byType(SyncPulseFloatingButton), findsOneWidget);
    expect(find.textContaining('Your next move.'), findsOneWidget);
    expect(find.textContaining('146'), findsNothing);

    // Tap floating SyncPulse AI Support button -> opens Right-Side drawer
    await tester.tap(find.byType(SyncPulseFloatingButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();
    expect(find.text('SyncPulse AI'), findsOneWidget);

    // Tap a starter prompt inside SyncPulse AI drawer and verify matched services reply
    await tester.tap(find.text('Shopify + AI workflow'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.textContaining('Syncognix Pro packages matching'), findsOneWidget);

    // Close Right-Side drawer
    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    // Toggle theme from Dark -> Light
    final toggleFinder = find.byIcon(Icons.light_mode_outlined);
    expect(toggleFinder, findsOneWidget);
    await tester.tap(toggleFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);

    // Open Right-Side navigation drawer
    await tester.tap(find.byTooltip('Explore menu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();
    expect(find.text('Services & Pricing'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    // Navigate across all Liquid Glass icon tabs via tooltip semantics
    await tester.tap(find.byTooltip('Services'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Explore Services'), findsOneWidget);
    expect(find.textContaining('146'), findsNothing);

    await tester.tap(find.byTooltip('Projects'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Projects & Portal'), findsOneWidget);

    await tester.tap(find.byTooltip('Support'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Client Support'), findsOneWidget);

    await tester.tap(find.byTooltip('Account'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Account & Settings'), findsOneWidget);

    expect(tester.takeException(), isNull);
    AppServices.instance.supabase?.auth.stopAutoRefresh();
  });

  testWidgets(
      'All main tabs render with ZERO overflow on compact 360x640 screen at 1.3x text scale',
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
            textScaler: TextScaler.linear(1.3),
          ),
          child: SyncognixApp(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(SyncPulseHeroCard), findsOneWidget);
    expect(find.byType(LiquidGlassNavBar), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Cycle every tab at 360x640 @ 1.3x scale to guarantee zero overflow anywhere
    for (final tab in ['Services', 'Projects', 'Support', 'Account']) {
      await tester.tap(find.byTooltip(tab));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      final err = tester.takeException();
      if (err != null) {
        fail('Overflow/error on $tab tab:\n$err');
      }
    }

    // Open SyncPulse AI Right-Side drawer at 360x640 @ 1.3x scale
    await tester.tap(find.byType(SyncPulseFloatingButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(tester.takeException(), isNull);

    AppServices.instance.supabase?.auth.stopAutoRefresh();
  });

  testWidgets('Wide tablet layout renders top navigation bar & SyncPulse without overflow',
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

    expect(find.text('Services'), findsWidgets);
    expect(find.byType(SyncPulseFloatingButton), findsOneWidget);
    expect(find.textContaining('146'), findsNothing);
    expect(tester.takeException(), isNull);
    AppServices.instance.supabase?.auth.stopAutoRefresh();
  });
}
