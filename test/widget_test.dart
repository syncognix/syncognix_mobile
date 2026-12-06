import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncognix_mobile/core/services/app_services.dart';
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
      AppServices.friendlyErrorMessage(Exception('SocketException: Failed host lookup')),
      contains('No internet connection'),
    );
  });

  testWidgets('Syncognix splash transitions to home, navigates tabs, and toggles theme', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          servicesCatalogProvider.overrideWith((ref) async => loadedCatalog),
        ],
        child: const SyncognixApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // Splash screen displays tagline
    expect(find.text('INNOVATE · TRANSFORM · THRIVE'), findsOneWidget);

    // Advance past splash bootstrap timeout
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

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
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);

    // Navigate across all bottom navigation tabs
    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    expect(find.text('Services & Pricing'), findsOneWidget);
    expect(find.text('146 services · 11 disciplines'), findsOneWidget);

    await tester.tap(find.text('Projects'));
    await tester.pumpAndSettle();
    expect(find.text('Projects & Portal'), findsOneWidget);

    await tester.tap(find.text('Support'));
    await tester.pumpAndSettle();
    expect(find.text('Client Support'), findsOneWidget);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Account & Settings'), findsOneWidget);

    expect(tester.takeException(), isNull);
    AppServices.instance.supabase?.auth.stopAutoRefresh();
  });

  testWidgets('Home layout renders without overflow on compact Android 10 screen', (tester) async {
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
    await tester.pumpAndSettle();

    expect(find.textContaining('Your next move.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    AppServices.instance.supabase?.auth.stopAutoRefresh();
  });

  testWidgets('Wide tablet layout renders top navigation bar without overflow', (tester) async {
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
    await tester.pumpAndSettle();

    expect(find.text('Services (146)'), findsOneWidget);
    expect(tester.takeException(), isNull);
    AppServices.instance.supabase?.auth.stopAutoRefresh();
  });
}
