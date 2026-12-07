import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncognix_mobile/core/widgets/syncpulse_hero_card.dart';
import 'package:syncognix_mobile/features/services/data/services_repository.dart';
import 'package:syncognix_mobile/features/services/models/service_models.dart';
import 'package:syncognix_mobile/features/syncpulse/syncpulse_agent.dart';
import 'package:syncognix_mobile/main.dart';

Future<void> _loadRealFonts() async {
  final home = Platform.environment['HOME'] ?? '';
  final fontDir = '$home/development/flutter/bin/cache/artifacts/material_fonts';

  Future<ByteData> readFont(String filename) async {
    final bytes = await File('$fontDir/$filename').readAsBytes();
    return ByteData.sublistView(bytes);
  }

  // Load Material Icons so every Icon() renders sharply
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(readFont('MaterialIcons-Regular.otf'));
  await iconLoader.load();

  // Map every weight variant that GoogleFonts.inter / outfit / spaceGrotesk emits
  final weightFiles = <FontWeight, String>{
    FontWeight.w300: 'Roboto-Light.ttf',
    FontWeight.w400: 'Roboto-Regular.ttf',
    FontWeight.w500: 'Roboto-Medium.ttf',
    FontWeight.w600: 'Roboto-Medium.ttf',
    FontWeight.w700: 'Roboto-Bold.ttf',
    FontWeight.w800: 'Roboto-Black.ttf',
    FontWeight.w900: 'Roboto-Black.ttf',
  };

  final loadedFamilies = <String>{};
  Future<void> registerFamily(String? family, String filename) async {
    if (family == null || family.isEmpty || !loadedFamilies.add(family)) return;
    final loader = FontLoader(family)..addFont(readFont(filename));
    await loader.load();
  }

  // Base Roboto with full weight set
  final roboto = FontLoader('Roboto');
  for (final f in {
    'Roboto-Light.ttf',
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Black.ttf',
  }) {
    roboto.addFont(readFont(f));
  }
  await roboto.load();
  loadedFamilies.add('Roboto');

  for (final entry in weightFiles.entries) {
    final w = entry.key;
    final file = entry.value;
    await registerFamily(GoogleFonts.inter(fontWeight: w).fontFamily, file);
    await registerFamily(GoogleFonts.outfit(fontWeight: w).fontFamily, file);
    await registerFamily(GoogleFonts.spaceGrotesk(fontWeight: w).fontFamily, file);
  }
  await registerFamily('Inter', 'Roboto-Regular.ttf');
  await registerFamily('Outfit', 'Roboto-Bold.ttf');
  await registerFamily('SpaceGrotesk', 'Roboto-Bold.ttf');
}

Future<void> _capturePng(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String outPath,
) async {
  // Ensure all bundled images & SVGs finish decoding
  await tester.runAsync(() async {
    final ctx = boundaryKey.currentContext;
    if (ctx != null) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));

  final boundary =
      boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 2.5));
  final byteData = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  final outFile = File(outPath);
  outFile.parent.createSync(recursive: true);
  outFile.writeAsBytesSync(byteData!.buffer.asUint8List());
  image!.dispose();
}

void main() {
  late ServicesCatalog loadedCatalog;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    await _loadRealFonts();
    loadedCatalog = await ServicesRepository().loadCatalog();
  });

  testWidgets('Capture 6 Play Store 1080x1920 screenshots', (tester) async {
    SharedPreferences.setMockInitialValues({});

    // 432 x 768 dp @ 2.5x DPR = exact 1080 x 1920 px (9:16 promotion-eligible!)
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    tester.view.padding = const FakeViewPadding(top: 60, bottom: 32);
    tester.view.viewPadding = const FakeViewPadding(top: 60, bottom: 32);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetPadding();
      tester.view.resetViewPadding();
    });

    final boundaryKey = GlobalKey();
    const outDir =
        '/Applications/ServBay/www/Github/syncognix_mobile/play_store/screenshots';

    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: ProviderScope(
          overrides: [
            servicesCatalogProvider.overrideWith((ref) async => loadedCatalog),
          ],
          child: const SyncognixApp(),
        ),
      ),
    );

    // Wait past splash into Home screen
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(SyncPulseHeroCard), findsOneWidget);

    // Pre-cache all visible Image widgets in real async zone
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump(const Duration(milliseconds: 300));

    // 1. Home Hero (Dark Mode)
    await _capturePng(tester, boundaryKey, '$outDir/01_home_syncpulse_hero.png');

    // 2. SyncPulse AI Right-Side Drawer with live matched Pro packages
    await tester.tap(find.byType(SyncPulseFloatingButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Shopify + AI workflow'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await _capturePng(tester, boundaryKey, '$outDir/02_syncpulse_ai_drawer.png');

    // Close drawer
    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    // 3. Services Marketplace
    await tester.tap(find.byTooltip('Services'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump(const Duration(milliseconds: 300));
    await _capturePng(tester, boundaryKey, '$outDir/03_services_marketplace.png');

    // 4. Open first popular service card -> Service Detail with Starter/Growth/Scale tabs
    final businessWebsite = find.textContaining('Business Website').first;
    await tester.tap(businessWebsite);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump(const Duration(milliseconds: 300));
    await _capturePng(tester, boundaryKey, '$outDir/04_service_detail_packages.png');

    // Navigate back & open Projects & Portal tab
    final backBtn = find.byTooltip('Back');
    if (backBtn.evaluate().isNotEmpty) {
      await tester.tap(backBtn.first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
    }

    // 5. Projects & Client Portal Hub
    await tester.tap(find.byTooltip('Projects'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await _capturePng(tester, boundaryKey, '$outDir/05_projects_client_portal.png');

    // 6. Crisp Light Mode showcase on Home
    await tester.tap(find.byTooltip('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final lightToggle = find.byIcon(Icons.light_mode_outlined);
    if (lightToggle.evaluate().isNotEmpty) {
      await tester.tap(lightToggle.first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
    }
    await _capturePng(tester, boundaryKey, '$outDir/06_home_light_mode.png');
  });
}
