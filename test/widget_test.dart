import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syncognix_mobile/features/services/data/services_repository.dart';
import 'package:syncognix_mobile/main.dart';

void main() {
  testWidgets('Syncognix app boots and displays hero headline', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SyncognixApp()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Your next move.'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
  });

  test('Services catalog loads all 11 categories and 146 services', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final repo = ServicesRepository();
    final catalog = await repo.loadCatalog();

    expect(catalog.categories.length, 11);
    expect(catalog.services.length, 146);
  });
}
