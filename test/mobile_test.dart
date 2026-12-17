import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncognix_mobile/core/services/play_catalog.dart';
import 'package:syncognix_mobile/core/services/syncognix_api_client.dart';
import 'package:syncognix_mobile/core/theme/syncognix_theme.dart';
import 'package:syncognix_mobile/features/auth/presentation/auth_screens.dart';
import 'package:syncognix_mobile/features/auth/presentation/session_lock.dart';
import 'package:syncognix_mobile/features/auth/providers/auth_provider.dart';
import 'package:syncognix_mobile/features/portal/data/portal_repository.dart';
import 'package:syncognix_mobile/features/home/presentation/home_screen.dart';
import 'package:syncognix_mobile/features/portal/presentation/portal_screens.dart';
import 'package:syncognix_mobile/features/public_pages/presentation/about_and_process_screens.dart';
import 'package:syncognix_mobile/features/public_pages/presentation/contact_and_brief_screens.dart';
import 'package:syncognix_mobile/features/public_pages/presentation/offers_and_plans_screens.dart';
import 'package:syncognix_mobile/features/services/data/services_repository.dart';
import 'package:syncognix_mobile/features/services/models/service_models.dart';
import 'package:syncognix_mobile/features/services/presentation/category_services_screen.dart';
import 'package:syncognix_mobile/features/services/presentation/service_detail_screen.dart';
import 'package:syncognix_mobile/features/services/presentation/services_screen.dart';
import 'package:syncognix_mobile/features/syncpulse/syncpulse_agent.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ServicesCatalog catalog;
  setUpAll(() async {
    catalog = await ServicesRepository().loadCatalog();
  });
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });
  test('Migrate a legacy session once and clear the secure copy on logout',
      () async {
    SharedPreferences.setMockInitialValues({
      'syncognix_bearer_token': 'sample',
      'syncognix_cached_user':
          jsonEncode({'id': '123', 'email': 'example@example.com'}),
    });
    final first = SyncognixApiClient();
    await first.loadSession();
    expect(first.currentUser?.id, '123');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);
    final next = SyncognixApiClient();
    await next.loadSession();
    expect(next.token, 'sample');
    await next.clearSession();
    final after = SyncognixApiClient();
    await after.loadSession();
    expect(after.token, isNull);
    expect(after.currentUser, isNull);
  });
  test('Reject gateway HTML and failed JSON, allow no content responses',
      () async {
    for (final invalid in [
      '<html>offline</html>',
      '{"success":false}',
      '{"error":"failed"}',
      '[]'
    ]) {
      final client = SyncognixApiClient(
          client: MockClient((_) async => http.Response(invalid, 200)));
      await expectLater(client.getJson('/test'), throwsA(isA<ApiException>()));
    }
    final empty = SyncognixApiClient(
        client: MockClient((_) async => http.Response('', 204)));
    expect(await empty.getJson('/test'), isEmpty);
  });
  test(
      'Every service has artwork, scope and a unique mapping for each priced package',
      () async {
    final assets = (await AssetManifest.loadFromAssetBundle(rootBundle))
        .listAssets()
        .toSet();
    for (final slug in [
      ...catalog.categories.map((c) => c.slug),
      ...catalog.services.map((s) => s.slug),
      'studio-mark',
      'studio-steps',
      'studio-rings',
      'studio-stack'
    ]) {
      expect(assets, contains('assets/glass/$slug.webp'));
    }
    final ids = <String>{};
    for (final service in catalog.services) {
      expect(service.deliverables, isNotEmpty, reason: service.slug);
      for (final tier in service.packages) {
        expect(tier.features, isNotEmpty, reason: service.slug);
        if (service.slug == 'website-care-plan' && tier.name == 'Essential') {
          expect(tier.billing, '/mo');
          expect(tier.price, 350);
        }
        expect(tier.scopeKey, 'service/${service.slug}/${tier.name}');
        if (tier.price > 999 ||
            [
              'network-setup',
              'product-brand-photography',
              'blockchain-development'
            ].contains(service.slug)) {
          expect(tier.playProductId, isNull);
          expect(tier.scopeGuidance, isNotEmpty);
          continue;
        }
        expect(tier.playProductId, matches(RegExp(r'^[a-z][a-z0-9_]{0,39}$')));
        expect(ids.add(tier.playProductId!), isTrue,
            reason: tier.playProductId);
      }
    }
  });
  test(
      'Multiword search normalizes whitespace, punctuation, budget and category',
      () {
    final hits = matchingServices(catalog,
        query: ' chatbot    AI  ', category: 'ai-automation');
    expect(hits.map((s) => s.slug), contains('ai-chatbot'));
    expect(matchingServices(catalog, query: '  '),
        hasLength(catalog.services.length));
    expect(
        matchingServices(catalog, budget: Budget.small)
            .every((s) => s.startingPrice > 0 && s.startingPrice < 1000),
        isTrue);
    expect(Budget.mid.accepts(1000), isTrue);
    expect(Budget.mid.accepts(3000), isTrue);
    expect(Budget.large.accepts(3000), isFalse);
    expect(matchingServices(catalog, category: 'invalid'), isEmpty);
  });

  Future<void> show(WidgetTester tester, Widget screen,
      {Size size = const Size(320, 600),
      double scale = 1.6,
      PortalSnapshot? snapshot}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewInsets();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [
        servicesCatalogProvider.overrideWith((ref) async => catalog),
        if (snapshot != null)
          portalSnapshotProvider.overrideWith((ref) async => snapshot)
      ],
      child: MaterialApp(theme: SyncognixTheme.lightTheme, home: screen),
    ));
    await tester.pump();
    if (snapshot != null) {
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
          .read(authProvider.notifier)
          .syncUser(const SyncognixUser(
              id: 'sample',
              email: 'client@example.com',
              firstName: 'Test',
              lastName: 'Customer'));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 700));
  }

  for (final screen in const <Widget>[
    HomeScreen(),
    ServicesScreen(),
    ProjectsTabScreen(),
    SupportTabScreen(),
    AccountTabScreen(),
    CategoryServicesScreen(categorySlug: 'web-app-development'),
    ServiceDetailScreen(
        categorySlug: 'ai-automation', serviceSlug: 'ai-chatbot'),
    EngagementPlansScreen(),
    ExclusiveOffersScreen(),
    AboutScreen(),
    HowWeWorkScreen(),
    SolutionsScreen(),
    ContactScreen(),
    ProjectBriefScreen(),
    LegalScreen(docType: 'privacy'),
    LoginScreen(),
    SignUpScreen(),
    ForgotPasswordScreen(),
    UpdatePasswordScreen(),
    DocumentsScreen(),
    BillingScreen(),
    NotificationsScreen(),
  ]) {
    testWidgets(
        '${screen.runtimeType} scrolls on a narrow phone with large type',
        (tester) async {
      await show(tester, screen);
      expect(tester.takeException(), isNull);
      final scroll = find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down);
      if (scroll.evaluate().isEmpty) return;
      final state = tester.state<ScrollableState>(scroll.first);
      for (int page = 0; page < 28; page++) {
        if (!state.mounted ||
            !state.position.hasContentDimensions ||
            state.position.extentAfter < 1) {
          break;
        }
        state.position.jumpTo((state.position.pixels + 410)
            .clamp(0, state.position.maxScrollExtent));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        expect(tester.takeException(), isNull, reason: 'page $page');
      }
    });
  }
  for (final screen in const <Widget>[
    ProjectsTabScreen(),
    ProjectDetailScreen(projectId: 'demo'),
    DocumentsScreen(),
    SupportTabScreen(),
    AccountTabScreen(),
    BillingScreen(),
    NotificationsScreen(),
  ]) {
    testWidgets(
        '${screen.runtimeType} with a populated workspace at large text sizes',
        (tester) async {
      final snapshot = PortalSnapshot.fromMap({
        'projects': [
          {
            'id': 'demo',
            'name': 'Mobile storefront redesign',
            'phase': 'Awaiting final design approval',
            'progress': 61
          }
        ],
        'milestones': [
          {
            'id': 'milestone',
            'project_id': 'demo',
            'title': 'Review access',
            'status': 'in progress'
          }
        ],
        'tasks': [
          {
            'id': 'task',
            'project_id': 'demo',
            'title': 'Final testing',
            'status': 'awaiting feedback'
          }
        ],
        'documents': [
          {'id': 'file', 'name': 'onboarding-workbook-2026.pdf'}
        ],
        'notifications': [
          {
            'id': 'notice',
            'title': 'Payment received',
            'category': 'Project notifications'
          }
        ],
        'invoices': [
          {'id': 'invoice', 'status': 'processing', 'amount_usd': 25.0}
        ],
        'subscriptions': [
          {
            'id': 'monthly',
            'status': 'awaiting payment',
            'plan_name': 'Monthly support'
          }
        ],
        'tickets': [
          {
            'id': 'question',
            'subject': 'Help with a missed invoice',
            'status': 'Waiting for response'
          }
        ],
      });
      await show(tester, screen, snapshot: snapshot);
      expect(tester.takeException(), isNull);
      final scroll = find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down);
      if (scroll.evaluate().isEmpty) return;
      final state = tester.state<ScrollableState>(scroll.first);
      for (int i = 0; i < 24 && state.position.extentAfter > 0; i++) {
        state.position.jumpTo((state.position.pixels + 390)
            .clamp(0, state.position.maxScrollExtent));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    });
  }
  testWidgets(
      'A protected workspace locks again after the app leaves the foreground',
      (tester) async {
    await show(tester,
        const SessionLock(child: Scaffold(body: Text('Account content'))),
        snapshot: const PortalSnapshot(), scale: 1);
    final notifier =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
            .read(authProvider.notifier);
    await notifier.setBiometricEnabled(true);
    await tester.pump();
    expect(find.text('Account content'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('Account content'), findsNothing);
    expect(find.text('Workspace locked'), findsOneWidget);
    await tester.tap(find.text('Sign out'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Workspace locked'), findsNothing);
  });
  test('All featured packages route to a Play ID or a written scope', () {
    expect(
        playOffers.keys.toSet().intersection(scopeKeys.keys.toSet()), isEmpty);
    expect(playOffers.length + scopeKeys.length, 19);
    for (final item in additionalScopes) {
      expect(scopeKeys[item.$1], startsWith('plan/'));
    }
    final tiers = catalog.services.expand((s) => s.packages);
    expect(tiers.map((t) => t.scopeKey).toSet().length, 438);
    expect(tiers.where((t) => t.playProductId != null), hasLength(100));
    for (final key in scopeKeys.values.where((k) => k.startsWith('service/'))) {
      expect(tiers.singleWhere((t) => t.scopeKey == key).playProductId, isNull);
    }
  });

  testWidgets('A scoped brief preserves the exact package and avoids payment',
      (tester) async {
    await show(
        tester,
        const ProjectBriefScreen(
            selection: ScopeSelection(
          'service/blockchain-development/Crypto Payments',
          'Blockchain · Crypto Payments',
          'USD \$4,950 one-time',
          guidance: 'Written eligibility review required before payment.',
        )));
    expect(find.text('Blockchain · Crypto Payments'), findsOneWidget);
    expect(find.text('USD \$4,950 one-time'), findsOneWidget);
    expect(find.textContaining('Written eligibility review'), findsOneWidget);
    expect(find.textContaining('no charge'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'Project brief validates input and Android back preserves entered data',
      (tester) async {
    await show(tester, const ProjectBriefScreen(),
        size: const Size(390, 820), scale: 1);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.textContaining('valid work email'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Test user');
    await tester.enterText(find.byType(TextField).at(1), 'test@example.com');
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Step 2 of 5'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Test user'), findsOneWidget);
  });
  testWidgets(
      'Landscape service search leaves room for the keyboard and restores the list',
      (tester) async {
    await show(tester, const ServicesScreen(),
        size: const Size(720, 360), scale: 1.4);
    await tester.enterText(find.byType(TextField), '  chatbot  ');
    tester.view.viewInsets = const FakeViewPadding(bottom: 234);
    await tester.pump();
    expect(tester.getBottomRight(find.byType(TextField)).dy,
        lessThanOrEqualTo(126));
    expect(tester.takeException(), isNull);
    tester.view.resetViewInsets();
    await tester.pump();
    expect(find.byType(ServiceRow), findsWidgets);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.text('Web & Apps'), findsOneWidget);
  });

  for (final size in [const Size(320, 568), const Size(740, 360)]) {
    testWidgets(
        'SyncPulse shows permission context before recording and exits cleanly at $size',
        (tester) async {
      await show(tester, const SyncPulsePage(), size: size, scale: 1.25);
      await tester.tap(find.byTooltip('Voice'));
      await tester.pump();
      expect(find.textContaining('Audio streams for transcription'),
          findsOneWidget);
      expect(find.byTooltip('Speak'), findsOneWidget);
      expect(find.byTooltip('End voice').hitTestable(), findsOneWidget);
      expect(find.byTooltip('Speak').hitTestable(), findsOneWidget);
      await tester.pump();
      await tester.tap(find.byTooltip('End voice'));
      await tester.pump();
      expect(find.byTooltip('Voice'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Landscape keyboard keeps the assistant composer on screen',
      (tester) async {
    await show(tester, const HomeScreen(),
        size: const Size(720, 360), scale: 1.4);
    await tester.tap(find.byType(SyncPulseFloatingButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    tester.view.viewInsets = const FakeViewPadding(bottom: 218);
    await tester.pump();
    expect(tester.getBottomRight(find.byType(TextField).last).dy,
        lessThanOrEqualTo(142));
    expect(tester.takeException(), isNull);
  });
}
