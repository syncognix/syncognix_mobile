import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syncognix_mobile/features/services/data/services_repository.dart';
import 'package:syncognix_mobile/main.dart';

void main() {
  testWidgets('Syncognix splash transitions to home and toggles theme', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SyncognixApp()));
    await tester.pump(const Duration(milliseconds: 200));

    // Splash screen displays tagline
    expect(find.text('INNOVATE · TRANSFORM · THRIVE'), findsOneWidget);

    // Advance past 1.7s splash timer
    await tester.pump(const Duration(seconds: 2));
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
  });

  test('Services catalog loads all 11 categories and 146 services', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final repo = ServicesRepository();
    final catalog = await repo.loadCatalog();

    expect(catalog.categories.length, 11);
    expect(catalog.services.length, 146);

    // Ensure zero UTF-8 mojibake in the entire 146-service catalog
    for (final s in catalog.services) {
      expect(s.title.contains('â€'), isFalse);
      expect(s.description.contains('â€'), isFalse);
      expect(s.title.contains('Â·'), isFalse);
    }
  });
}
