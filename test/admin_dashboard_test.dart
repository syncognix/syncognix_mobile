import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:syncognix_mobile/core/services/syncognix_api_client.dart';
import 'package:syncognix_mobile/features/admin/admin_screen.dart';

void main() {
  test('actions match the website and closed tickets cannot receive replies',
      () {
    final actions = <String>{};
    for (final area in sections.keys) {
      final d = {'projects': [], 'organizations': [], 'scopes': []};
      final r = {'id': 'example', 'status': 'active', 'uses': 0};
      final create = creation(area, d);
      if (create != null) actions.add(create.action);
      actions.addAll(tasks(area, r, d).map((task) => task.action));
    }
    actions.add(milestone({'id': 'project'}, {'id': 'milestone'}).action);
    expect(actions.length, 15);
    expect(tasks('support', {'id': 'a', 'status': 'closed'}, {}).single.action,
        'updateTicketStatus');
    expect(
        tasks('invoices', {'payment_id': 'a', 'status': 'sent'}, {}), isEmpty);
  });
  for (final width in [320.0, 1100.0]) {
    testWidgets('admin can open a ticket and save an internal note at $width',
        (tester) async {
      tester.view.physicalSize = Size(width, 840);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Json? submitted;
      final api = SyncognixApiClient(client: MockClient((req) async {
        if (req.method == 'POST') {
          submitted = jsonDecode(req.body);
          return http.Response('{"ok":true}', 200);
        }
        final overview = req.url.queryParameters['section'] == 'overview';
        return http.Response(
            jsonEncode(overview
                ? {
                    'counts': {'urgent': 1},
                    'rows': []
                  }
                : {
                    'rows': [
                      {
                        'id': 'ticket',
                        'status': 'open',
                        'subject': 'Need access'
                      }
                    ]
                  }),
            200);
      }));
      final router = GoRouter(routes: [
        GoRoute(path: '/', builder: (_, __) => AdminWorkspace(api: api))
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      await tester.tap(find.text('urgent tickets'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Need access'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Internal note'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'For staff only');
      await tester.tap(find.widgetWithText(FilledButton, 'Internal note'));
      await tester.pumpAndSettle();
      expect(submitted, {
        'action': 'replyToSupportTicket',
        'fields': {
          'ticket_id': 'ticket',
          'message': 'For staff only',
          'internal_note': 'on'
        }
      });
    });
  }
}
